# Bozuk stack: çözüm (eğitmen için, atölyeden sonra paylaş)

1. **Port eşlemesi yanlış:** `8000:8080` → uygulama 8000'de dinliyor, `8000:8000` olmalı.
2. **Veritabanı adı yanlış:** `DATABASE_URL` içinde host `postgres`, servisin adı `db`.
3. **Redis farklı ağda:** `cache` servisi `frontend` ağında, `api` ise `backend`'de; aynı ağa al.
4. **Hazır olmayı beklemiyor:** `depends_on` sadece başlama sırasını belirler. `db` için healthcheck ekleyip
   `condition: service_healthy` kullan; yoksa API, PostgreSQL hazır olmadan bağlanmaya çalışıp çöker.

Bonus: veritabanında volume yok, `docker compose down` sonrası veri kaybolur.
