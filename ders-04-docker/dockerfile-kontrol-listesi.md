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

## Dockerfile.tek-asama için cevap anahtarı (eğitmen)
1. `python:3.13` tam imaj (~1 GB) → `python:3.13-slim`
2. `COPY . .` en başta: her kod değişikliğinde bağımlılıklar yeniden kurulur
3. `.dockerignore` yok: `.git`, testler, `.venv` imaja girer
4. vim, curl, build-essential son imajda
5. apt cache temizlenmiyor
6. Root kullanıcı
7. Şifre `ENV` ile imaja gömülmüş (`docker history` ile görünür)
8. `CMD` shell formunda: SIGTERM uvicorn'a ulaşmaz
9. Healthcheck yok
10. pip cache imajda kalıyor
