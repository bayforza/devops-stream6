"""Gorev API

Kurs boyunca aynı uygulama kullanılır:
  Ders 4-5  : Docker, Compose, Trivy
  Ders 6-8  : Kubernetes, Helm, Ingress
  Ders 9-10 : CI/CD, Jenkins, Argo CD
  Ders 12   : /metrics ile Prometheus, JSON loglar ile ELK
"""
from __future__ import annotations

import asyncio
import json
import logging
import random
import sys
import time

from fastapi import FastAPI, HTTPException, Request, Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest
from pydantic import BaseModel, Field
from starlette.routing import Match

from . import __version__, config
from .cache import Cache
from .storage import build_storage


# --- Loglama: tek satır JSON, ELK/Fluent Bit kolayca ayrıştırır ---------------
class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        payload = {
            "ts": self.formatTime(record, "%Y-%m-%dT%H:%M:%S%z"),
            "level": record.levelname,
            "msg": record.getMessage(),
            "service": "gorev-api",
            "env": config.APP_ENV,
        }
        if record.exc_info:
            payload["exception"] = self.formatException(record.exc_info)
        payload.update(getattr(record, "extra_fields", {}))
        return json.dumps(payload, ensure_ascii=False)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
log = logging.getLogger("gorev_api")
log.addHandler(handler)
log.setLevel(logging.INFO)
log.propagate = False

# --- Metrikler (RED yöntemi: Rate, Errors, Duration) ---------------------------
REQUESTS = Counter("http_requests_total", "HTTP istek sayısı", ["method", "path", "status"])
LATENCY = Histogram("http_request_duration_seconds", "HTTP istek süresi", ["method", "path"])
CACHE_HITS = Counter("gorev_cache_hits_total", "Önbellekten dönen liste istekleri")

app = FastAPI(title="Gorev API", version=__version__)
storage = build_storage()
cache = Cache(config.REDIS_URL)


class TodoIn(BaseModel):
    title: str = Field(min_length=1, max_length=200)


class TodoPatch(BaseModel):
    done: bool


@app.middleware("http")
async def observe(request: Request, call_next):
    # Route şablonunu (/todos/{todo_id}) etiket olarak kullan, aksi halde metrik sayısı patlar.
    start = time.perf_counter()
    path = request.url.path
    if path not in ("/health", "/ready", "/metrics"):
        if config.EXTRA_LATENCY_MS:
            await asyncio.sleep(config.EXTRA_LATENCY_MS / 1000)
        if config.FAIL_RATE and random.random() < config.FAIL_RATE:
            log.error("simule edilen hata", extra={"extra_fields": {"path": path, "cause": "FAIL_RATE"}})
            response = Response(
                status_code=500, content='{"detail":"simule edilen hata"}', media_type="application/json"
            )
            _record(request, response, start)
            return response
    try:
        response = await call_next(request)
    except Exception as exc:
        # Yakalanmayan hata (ör. veritabanı kopması) da metrikte ve logda 500 olarak görünmeli.
        log.exception("beklenmeyen hata", extra={"extra_fields": {"path": path, "cause": type(exc).__name__}})
        response = Response(
            status_code=500, content='{"detail":"beklenmeyen hata"}', media_type="application/json"
        )
    _record(request, response, start)
    return response


def _route_path(request: Request) -> str:
    route = request.scope.get("route")
    if route is None:  # istek router'a ulaşmadan cevaplandı (FAIL_RATE): şablonu kendimiz bul
        route = next((r for r in app.router.routes if r.matches(request.scope)[0] == Match.FULL), None)
    return getattr(route, "path", "diger")


def _record(request: Request, response: Response, start: float) -> None:
    path = _route_path(request)
    elapsed = time.perf_counter() - start
    REQUESTS.labels(request.method, path, str(response.status_code)).inc()
    LATENCY.labels(request.method, path).observe(elapsed)
    if path not in ("/health", "/ready", "/metrics"):
        log.info(
            "istek",
            extra={"extra_fields": {
                "method": request.method, "path": request.url.path,
                "status": response.status_code, "duration_ms": round(elapsed * 1000, 1),
            }},
        )


@app.get("/")
def root() -> dict:
    return {"app": "gorev-api", "version": config.APP_VERSION, "env": config.APP_ENV}


@app.get("/health")
def health() -> dict:
    """Liveness: süreç ayakta mı?"""
    return {"status": "ok"}


@app.get("/ready")
def ready(response: Response) -> dict:
    """Readiness: bağımlılıklar (PostgreSQL, Redis) hazır mı?"""
    checks = {"database": storage.ping(), "cache": cache.ping()}
    if not all(checks.values()):
        response.status_code = 503
    return {"status": "ready" if all(checks.values()) else "not-ready", "checks": checks}


@app.get("/metrics")
def metrics() -> Response:
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)


@app.get("/todos")
def list_todos() -> list[dict]:
    cached = cache.get_list()
    if cached is not None:
        CACHE_HITS.inc()
        return cached
    items = storage.list()
    cache.set_list(items)
    return items


@app.post("/todos", status_code=201)
def create_todo(body: TodoIn) -> dict:
    item = storage.create(body.title)
    cache.invalidate()
    return item


@app.get("/todos/{todo_id}")
def get_todo(todo_id: int) -> dict:
    item = storage.get(todo_id)
    if not item:
        raise HTTPException(status_code=404, detail="görev bulunamadı")
    return item


@app.patch("/todos/{todo_id}")
def update_todo(todo_id: int, body: TodoPatch) -> dict:
    item = storage.set_done(todo_id, body.done)
    if not item:
        raise HTTPException(status_code=404, detail="görev bulunamadı")
    cache.invalidate()
    return item


@app.delete("/todos/{todo_id}", status_code=204)
def delete_todo(todo_id: int) -> Response:
    if not storage.delete(todo_id):
        raise HTTPException(status_code=404, detail="görev bulunamadı")
    cache.invalidate()
    return Response(status_code=204)
