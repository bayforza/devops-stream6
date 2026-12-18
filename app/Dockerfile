# syntax=docker/dockerfile:1
# Ders 4: multi-stage build. Derleme araçları ilk aşamada kalır, son imaj küçük ve non-root olur.

# ---- 1. aşama: bağımlılıkları kur ------------------------------------------
FROM python:3.13-slim AS build
WORKDIR /build
ENV PIP_NO_CACHE_DIR=1 PIP_DISABLE_PIP_VERSION_CHECK=1
COPY requirements.txt .
# Bağımlılıkları ayrı bir klasöre kur; kaynak kod değişince bu katman cache'ten gelir.
RUN pip install --prefix=/install -r requirements.txt

# ---- 2. aşama: çalışma imajı -------------------------------------------------
FROM python:3.13-slim AS runtime
ARG APP_VERSION=0.1.0
LABEL org.opencontainers.image.title="gorev-api" \
      org.opencontainers.image.source="https://github.com/<kullanici>/devops-stream6" \
      org.opencontainers.image.version="${APP_VERSION}"
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 \
    PYTHONPATH=/app/src APP_VERSION=${APP_VERSION}

# Root olmayan kullanıcı (UID 10001): Kubernetes'te runAsNonRoot ile uyumlu.
RUN groupadd --system --gid 10001 app && useradd --system --uid 10001 --gid app app

# Ders 9: Trivy taramasının yakaladığı açıklar. İşletim sistemi paketlerini güncelle,
# çalışma anında gerekmeyen pip ve setuptools'u kaldır (eski sürümleri HIGH açık taşıyor).
RUN apt-get update && apt-get upgrade -y \
 && rm -rf /var/lib/apt/lists/* \
 && python -m pip uninstall -y pip setuptools

COPY --from=build /install /usr/local
WORKDIR /app
COPY --chown=app:app src ./src

USER 10001
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
  CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/health').status==200 else 1)"
CMD ["uvicorn", "gorev_api.main:app", "--host", "0.0.0.0", "--port", "8000"]
