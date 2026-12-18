# Ders 4: Sanal Makineden Konteynere: Docker ile Uygulama Paketleme

**Tarih:** 30 Mart · **Süre:** 1,5 saat

## Hedefler
- VM ve konteyner farkını ölçerek görmek
- Güvenli, küçük ve cache dostu bir Dockerfile yazmak
- Multi-stage build ile imaj boyutunu düşürmek

## Dosyalar
| Dosya | Ne için |
|---|---|
| [Dockerfile.tek-asama](Dockerfile.tek-asama) | "Kötü" başlangıç: tek aşama, root kullanıcı, büyük taban imaj |
| [../app/Dockerfile](../app/Dockerfile) | Hedef: multi-stage, slim, non-root, healthcheck |
| [olcum.sh](olcum.sh) | Konteyner açılış süresini ve imaj boyutlarını ölçer |
| [dockerfile-kontrol-listesi.md](dockerfile-kontrol-listesi.md) | Mini görev ve ek materyal |

## Uygulama
```bash
# 1. Uygulamayı önce Docker'sız çalıştır
make venv && make test
cd app && .venv/bin/uvicorn gorev_api.main:app --app-dir src --reload   # http://localhost:8000/docs

# 2. "Kötü" imaj
docker build -f ders-04-docker/Dockerfile.tek-asama -t gorev-api:tek-asama app

# 3. Multi-stage imaj
docker build -t gorev-api:multi app

# 4. Karşılaştır
docker images gorev-api
bash ders-04-docker/olcum.sh

# 5. Container içinde kim çalışıyor?
docker run --rm gorev-api:tek-asama whoami   # root
docker run --rm gorev-api:multi whoami       # app
```

## Build cache deneyi
`app/src/gorev_api/main.py` içinde bir satırı değiştirip iki imajı tekrar build et. Multi-stage Dockerfile'da
`pip install` katmanı cache'ten gelir (CACHED), tek aşamalıda her seferinde baştan kurulur. Neden?

## VM ile karşılaştırma (eğitmen demosu)
Ders 2'deki EC2 ya da yerel bir Vagrant VM'in açılış süresi (`time vagrant up`) ile `olcum.sh` çıktısını
yan yana göster: dakikalar ve saniyenin altı.

## Mini görev
Kontrol listesiyle `Dockerfile.tek-asama` dosyasındaki tüm sorunları bul ve listele.
