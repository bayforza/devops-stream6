# Ders 5: Docker Compose, Registry ve İmaj Güvenliği

**Tarih:** 1 Nisan · **Süre:** 1,5 saat

## Hedefler
- Çok servisli uygulamayı Compose ile tek komutla ayağa kaldırmak
- Volume, network ve log yapılandırmasını anlamak
- İmajı Trivy ile tarayıp versiyonlu olarak registry'ye göndermek

## Dosyalar
| Dosya | Ne için |
|---|---|
| [docker-compose.yml](docker-compose.yml) | API + PostgreSQL + Redis |
| [bozuk-stack/](bozuk-stack) | Atölye: bilerek bozulmuş stack |
| [registry-ve-tagging.md](registry-ve-tagging.md) | Docker Hub, ECR, ACR, tagging, Trivy |
| [odev-1.md](odev-1.md) | Ödev 1 |

## Uygulama
```bash
make up                                   # stack'i başlat
docker compose -f ders-05-compose-registry/docker-compose.yml ps
curl localhost:8000/ready                 # database ve cache: true
curl -X POST localhost:8000/todos -H 'content-type: application/json' -d '{"title":"ilk görev"}'
curl localhost:8000/todos                 # ikinci çağrı Redis'ten gelir
curl -s localhost:8000/metrics | grep gorev_cache_hits_total

# Volume deneyi: veri konteyner silinince kalıyor mu?
docker compose -f ders-05-compose-registry/docker-compose.yml down     # volume'lar kalır
make up && curl localhost:8000/todos                                    # görev hâlâ orada
make down                                                               # -v ile volume'lar da silinir

# Network ve loglar
docker network ls | grep gorev
docker compose -f ders-05-compose-registry/docker-compose.yml logs api | head
```

## Atölye (20 dk)
Ekipler `bozuk-stack` klasöründeki stack'i ayağa kaldırıp 4 hatayı bulur. İlk bitiren ekip çözümünü anlatır.

## Ödev 1
[odev-1.md](odev-1.md): Güvenli Docker imajı oluşturma ve registry'ye gönderme. Son teslim: Ders 8 öncesi.
