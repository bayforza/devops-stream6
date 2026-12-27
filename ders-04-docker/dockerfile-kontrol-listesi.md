# Dockerfile En İyi Pratikler Kontrol Listesi

## Güvenlik
- [ ] Taban imaj resmi ve sürümü sabit (`python:3.13-slim`, `latest` değil)
- [ ] Mümkünse küçük taban imaj (slim, alpine, distroless)
- [ ] Root olmayan kullanıcı (`USER 10001`)
- [ ] Dockerfile ve imajda gizli bilgi yok (şifre, token, `.env`)
- [ ] `.dockerignore` ile `.git`, `.env`, test ve cache dosyaları dışarıda
- [ ] Gereksiz araç yok (vim, curl, derleyiciler son imajda kalmıyor)
- [ ] İmaj Trivy ile taranıyor, HIGH/CRITICAL açık yok

## İmaj boyutu
- [ ] Multi-stage build: derleme araçları ilk aşamada kalıyor
- [ ] `pip install --no-cache-dir` / `apt-get ... && rm -rf /var/lib/apt/lists/*`
- [ ] Birbiriyle ilgili `RUN` komutları tek katmanda

## Build cache
- [ ] Az değişen dosyalar (requirements.txt, package.json) önce kopyalanıyor
- [ ] Bağımlılık kurulumu kaynak kod kopyalanmadan önce
- [ ] `COPY . .` yerine sadece gerekenler kopyalanıyor

## Çalışma zamanı
- [ ] `CMD` exec formunda (`["uvicorn", ...]`): sinyaller (SIGTERM) uygulamaya ulaşır
- [ ] `EXPOSE` ile port belgelenmiş
- [ ] `HEALTHCHECK` ya da Kubernetes probe'ları için `/health` uç noktası var
- [ ] Konfigürasyon ortam değişkenleriyle veriliyor (12-factor)
- [ ] OCI label'ları (`org.opencontainers.image.*`) eklenmiş
