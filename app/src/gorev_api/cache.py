"""Redis önbelleği. REDIS_URL yoksa önbellek kapalıdır ve uygulama yine çalışır."""
from __future__ import annotations

import json

from . import config

LIST_KEY = "todos:list"


class Cache:
    def __init__(self, url: str) -> None:
        self._client = None
        if url:
            import redis  # yalnızca Redis kullanılırken gerekir

            self._client = redis.Redis.from_url(url, socket_timeout=1)

    @property
    def enabled(self) -> bool:
        return self._client is not None

    def get_list(self) -> list[dict] | None:
        if not self._client:
            return None
        try:
            raw = self._client.get(LIST_KEY)
            return json.loads(raw) if raw else None
        except Exception:
            return None  # önbellek hatası uygulamayı durdurmamalı

    def set_list(self, items: list[dict]) -> None:
        if self._client:
            try:
                self._client.setex(LIST_KEY, config.CACHE_TTL_SECONDS, json.dumps(items))
            except Exception:
                pass

    def invalidate(self) -> None:
        if self._client:
            try:
                self._client.delete(LIST_KEY)
            except Exception:
                pass

    def ping(self) -> bool:
        if not self._client:
            return True
        try:
            return bool(self._client.ping())
        except Exception:
            return False
