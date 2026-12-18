"""Görevlerin saklandığı katman: PostgreSQL varsa onu, yoksa belleği kullanır."""
from __future__ import annotations

import threading
from typing import Protocol

from . import config


class Storage(Protocol):
    def list(self) -> list[dict]: ...
    def get(self, todo_id: int) -> dict | None: ...
    def create(self, title: str) -> dict: ...
    def set_done(self, todo_id: int, done: bool) -> dict | None: ...
    def delete(self, todo_id: int) -> bool: ...
    def ping(self) -> bool: ...


class MemoryStorage:
    """Veritabanı olmadan çalışmak için basit bellek içi depo."""

    def __init__(self) -> None:
        self._items: dict[int, dict] = {}
        self._next_id = 1
        self._lock = threading.Lock()

    def list(self) -> list[dict]:
        return sorted(self._items.values(), key=lambda t: t["id"])

    def get(self, todo_id: int) -> dict | None:
        return self._items.get(todo_id)

    def create(self, title: str) -> dict:
        with self._lock:
            item = {"id": self._next_id, "title": title, "done": False}
            self._items[self._next_id] = item
            self._next_id += 1
            return item

    def set_done(self, todo_id: int, done: bool) -> dict | None:
        item = self._items.get(todo_id)
        if item:
            item["done"] = done
        return item

    def delete(self, todo_id: int) -> bool:
        return self._items.pop(todo_id, None) is not None

    def ping(self) -> bool:
        return True


class PostgresStorage:
    """PostgreSQL deposu. Tablo yoksa ilk açılışta oluşturur."""

    def __init__(self, dsn: str) -> None:
        import psycopg  # yalnızca PostgreSQL kullanılırken gerekir

        self._psycopg = psycopg
        self._dsn = dsn
        with self._conn() as conn:
            conn.execute(
                """CREATE TABLE IF NOT EXISTS todos (
                       id SERIAL PRIMARY KEY,
                       title TEXT NOT NULL,
                       done BOOLEAN NOT NULL DEFAULT FALSE
                   )"""
            )

    def _conn(self):
        return self._psycopg.connect(self._dsn, autocommit=True)

    @staticmethod
    def _row(row) -> dict:
        return {"id": row[0], "title": row[1], "done": row[2]}

    def list(self) -> list[dict]:
        with self._conn() as conn:
            rows = conn.execute("SELECT id, title, done FROM todos ORDER BY id").fetchall()
        return [self._row(r) for r in rows]

    def get(self, todo_id: int) -> dict | None:
        with self._conn() as conn:
            row = conn.execute("SELECT id, title, done FROM todos WHERE id = %s", (todo_id,)).fetchone()
        return self._row(row) if row else None

    def create(self, title: str) -> dict:
        with self._conn() as conn:
            row = conn.execute(
                "INSERT INTO todos (title) VALUES (%s) RETURNING id, title, done", (title,)
            ).fetchone()
        return self._row(row)

    def set_done(self, todo_id: int, done: bool) -> dict | None:
        with self._conn() as conn:
            row = conn.execute(
                "UPDATE todos SET done = %s WHERE id = %s RETURNING id, title, done", (done, todo_id)
            ).fetchone()
        return self._row(row) if row else None

    def delete(self, todo_id: int) -> bool:
        with self._conn() as conn:
            cur = conn.execute("DELETE FROM todos WHERE id = %s", (todo_id,))
        return cur.rowcount > 0

    def ping(self) -> bool:
        try:
            with self._conn() as conn:
                conn.execute("SELECT 1")
            return True
        except Exception:
            return False


def build_storage() -> Storage:
    if config.DATABASE_URL:
        return PostgresStorage(config.DATABASE_URL)
    return MemoryStorage()
