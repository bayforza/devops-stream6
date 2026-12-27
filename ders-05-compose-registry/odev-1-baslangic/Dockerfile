# ÖDEV 1 BAŞLANGIÇ: Bu Dockerfile çalışır ama üretime uygun değildir. Bilerek böyle bırakıldı.
# Görevin: multi-stage, küçük, root olmayan ve kritik zafiyeti olmayan bir imaja dönüştürmek.
FROM python:3.12.4

WORKDIR /app
COPY . .
RUN pip install -r requirements.txt

ENV PYTHONPATH=/app/src
EXPOSE 8000
CMD uvicorn gorev_api.main:app --host 0.0.0.0 --port 8000
