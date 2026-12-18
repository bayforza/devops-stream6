# Ders 1: DevOps Dönüşümü: DORA Metrikleri, Değer Akışı ve Ekip Kültürü

**Tarih:** 18 Mart · **Süre:** 1,5 saat

## Hedefler
- Teslim performansını DORA'nın 4 metriğiyle ölçebilmek
- Değer akışı haritasıyla (value stream map) bir darboğaz bulmak
- Kendi ekibin için küçük bir dönüşüm yol haritası çıkarmak

## Bu derste kullanılan dosyalar
| Dosya | Ne için |
|---|---|
| [dora-calisma-sayfasi.md](dora-calisma-sayfasi.md) | Kendi ekibinin 4 metriğini tahmin etmek (mini görev) |
| [deger-akisi-haritasi.md](deger-akisi-haritasi.md) | Atölye: commit'ten production'a giden yolu çizmek |
| [../docs/lab-kurulum-rehberi.md](../docs/lab-kurulum-rehberi.md) | Ders 2'den önce kurulması gereken araçlar |

## Örnek uygulamanın yolculuğu
Bu kurs boyunca `app/` klasöründeki **Gorev API** uygulaması adım adım şu hale gelecek:

```
kod ──► Docker imajı ──► registry ──► Jenkins CI ──► GitOps reposu ──► Argo CD ──► Kubernetes
          (Ders 4)       (Ders 5)     (Ders 10)        (Ders 10)        (Ders 10)    (Ders 6-8)
altyapı: Terraform (Ders 2-3) · sunucu konfigürasyonu: Ansible (Ders 11) · izleme: Prometheus/ELK (Ders 12)
```

## Atölye (20 dk)
1. Gruplara ayrılın (3-4 kişi).
2. Birinizin şirketinden gerçek bir değişikliği seçin: "bir satır kod değişikliği production'a nasıl gider?"
3. [deger-akisi-haritasi.md](deger-akisi-haritasi.md) şablonuyla her adımı, **işlem süresini** ve **bekleme süresini** yazın.
4. En uzun bekleme noktasını bulun ve bir iyileştirme önerin.
5. Her grup 2 dakikada paylaşır.

## Mini görev
DORA çalışma sayfasını kendi ekibin için doldur ve bir iyileştirme önerisi yaz.

## Ders 2'ye hazırlık
- Lab kurulum rehberindeki **zorunlu araçları** kur ve `make kontrol` çıktısının ekran görüntüsünü al.
- Bir AWS Free Tier hesabı aç (Ders 2) ve **bütçe alarmı** kurmayı unutma (rehberde anlatılıyor).
