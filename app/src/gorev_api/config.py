"""Uygulama ayarları ortam değişkenlerinden okunur (12-factor)."""
import os


def _env(name: str, default: str = "") -> str:
    return os.getenv(name, default).strip()


APP_ENV = _env("APP_ENV", "local")
APP_VERSION = _env("APP_VERSION", "0.1.0")

# Boş bırakılırsa uygulama bellekte çalışır (Ders 4'te veritabanı olmadan denemek için).
DATABASE_URL = _env("DATABASE_URL")
REDIS_URL = _env("REDIS_URL")
CACHE_TTL_SECONDS = int(_env("CACHE_TTL_SECONDS", "30"))

# Ders 12: hata ve gecikme simülasyonu. 0.0 = kapalı, 0.3 = isteklerin %30'u 500 döner.
FAIL_RATE = float(_env("FAIL_RATE", "0"))
EXTRA_LATENCY_MS = int(_env("EXTRA_LATENCY_MS", "0"))
