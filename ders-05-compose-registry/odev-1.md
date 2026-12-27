# Ödev 1: Güvenli Docker İmajı Oluşturma ve Registry'ye Gönderme

**Veriliş:** Ders 5 (1 Nisan) · **Son teslim:** 29 Nisan · **Puan:** 100 · **Geri bildirim:** teslimden sonra 7 gün içinde

## Senaryo
Ekibin Gorev API'yi eski bir Dockerfile ile paketliyor. İmaj 1,5 GB'tan büyük, root ile çalışıyor
ve güvenlik ekibi kritik zafiyetler yüzünden canlıya çıkışı durdurdu. Bu imajı üretime uygun hale getir.

## Başlangıç
Kaynak kod [app/](../app) klasöründe, başlangıç dosyaları [odev-1-baslangic/](odev-1-baslangic) klasöründe.
Fork'unun kök klasöründe:

```bash
mkdir odev-1
cp -r app/src app/tests app/pyproject.toml app/requirements-dev.txt odev-1/
cp ders-05-compose-registry/odev-1-baslangic/* odev-1/

docker build -t gorev-api:baslangic odev-1
docker run --rm -d --name baslangic -p 8000:8000 gorev-api:baslangic
sleep 3 && curl localhost:8000/ready                       # çalışıyor
docker exec baslangic id                                   # uid=0(root)
docker rm -f baslangic
trivy image --severity CRITICAL --ignore-unfixed gorev-api:baslangic
```

> Trivy'yi güncel tut ve sürümünü sabitle (ör. 0.77.0). 0.69.4, 0.69.5 ve 0.69.6 sürümlerini kullanma:
> Mart 2026'daki tedarik zinciri saldırısından etkilendiler
> ([GHSA-69fq-xp46-6x23](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23)).

## Görev
1. `odev-1/Dockerfile` dosyasını multi-stage olarak yeniden yaz, `.dockerignore` ekle.
2. İmajı Trivy ile tara ve **CRITICAL** zafiyetleri gider. İki kaynağı var: taban imajdaki işletim sistemi
   paketleri ve `requirements.txt` içindeki Python paketleri. Yalnızca taban imajı değiştirmek yetmez.
3. Sürüm yükselttiysen testleri çalıştır:
   `cd odev-1 && python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt && .venv/bin/python -m pytest -q`
4. İmajı Docker Hub, AWS ECR ya da Azure ACR'ye **git SHA ve SemVer** tag'leriyle gönder
   ([registry rehberi](registry-ve-tagging.md)).

`app/Dockerfile` Ders 4'ün örneğidir; ondan yararlanabilirsin. Değerlendirilen kısım, README'de her kararını
kendi ölçümünle gerekçelendirmen.

## Kabul kriterleri
- [ ] Multi-stage build kullanılmış
- [ ] Konteyner root olmayan kullanıcıyla çalışıyor (`docker run --rm <imaj> id` ile kanıtla)
- [ ] `trivy image --severity CRITICAL --ignore-unfixed --exit-code 1 <imaj>` hatasız bitiyor
- [ ] İmaj 300 MB'ın altında (`docker images`; yeni Docker sürümlerinde DISK USAGE sütunu)
- [ ] `.dockerignore` var; imajda `.git`, `.env`, `.venv` ya da test dosyası yok
- [ ] `HEALTHCHECK` tanımlı ve `docker ps` çıktısı `healthy` gösteriyor
- [ ] Testler geçiyor
- [ ] İmaj en az iki tag ile registry'de (ör. `3f2a9c1` ve `1.0.0`)

Düzeltmesi yayımlanmamış (`unfixed`) bir CRITICAL bulgu kalırsa puan kırılmaz; README'de adını ve neden
kabul edilebilir olduğunu yaz.

## Teslim
Fork'unda `odev-1/` klasörü:
- `Dockerfile`, `.dockerignore`, `requirements.txt`
- `trivy-once.json` ve `trivy-sonra.json` (`trivy image --format json -o trivy-sonra.json <imaj>`)
- `README.md`: registry'deki imajın adresi, aşağıdaki tablo ve düzelttiğin zafiyetlerden en az üçü
  (CVE numarası, paket, nasıl düzelttiğin)

| | Başlangıç | Sonuç |
|---|---|---|
| İmaj boyutu | | |
| CRITICAL (düzeltmesi olan) | | |
| HIGH (düzeltmesi olan) | | |
| Kullanıcı (`id`) | | |

LMS'e, fork'unun ve registry'deki imajın linklerini içeren kısa bir PDF ya da metin dosyası yükle. Repo ve imaj
herkese açık olmalı; private ise eğitmene okuma yetkisi ver.

## Puanlama (100)
| Ölçüt | Puan |
|---|---|
| Multi-stage ve küçük imaj | 25 |
| Güvenlik: non-root, gizli bilgi yok, kritik zafiyet yok | 30 |
| Registry ve tagging stratejisi | 20 |
| Build cache dostu katman sırası | 10 |
| README: ölçümler ve gerekçeler | 15 |

## Bonus (+10)
CI'da (GitHub Actions) imajı build edip Trivy taraması kritik bulguda pipeline'ı kıracak şekilde kurmak.

## Sık karşılaşılan sorunlar
- **`exec format error`:** Apple Silicon'da build edilen imaj amd64 sunucuda çalışmaz.
  `docker buildx build --platform linux/amd64 ...` kullan.
- **`denied: requested access to the resource is denied`:** imaj adı `<dockerhub-kullanici>/gorev-api` biçiminde
  olmalı ve önce `docker login` yapılmalı.
- **Zafiyet kaybolmuyor:** eski katman cache'ten geliyor olabilir. `docker build --pull --no-cache` ile dene.
