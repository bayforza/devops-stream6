# DORA Metrikleri Çalışma Sayfası

Ekibin için her metriği **tahmin et**, sonra kaynağını yaz (Git geçmişi, CI aracı, ticket sistemi, olay kayıtları).
Kesin veri yoksa sorun değil; amaç nerede durduğunu ve neyi ölçmen gerektiğini görmek. Tek bir uygulama ya da servis
seç: DORA metrikleri şirket ortalaması için değil, servis bazında anlamlıdır.

| Metrik | Soru | Senin ekibin | Veri kaynağı |
|---|---|---|---|
| **Hız (throughput)** | | | |
| Deployment frequency | Production'a ne sıklıkla deploy ediyorsunuz? | | |
| Lead time for changes | Bir commit'in production'a çıkması ne kadar sürüyor? | | |
| Failed deployment recovery time (eski adıyla MTTR) | Hatalı bir deploy'dan sonra servisi ne kadar sürede düzeltiyorsunuz? | | |
| **Kararsızlık (instability)** | | | |
| Change failure rate | Deploy'ların yüzde kaçı acil müdahale (rollback, hotfix) gerektiriyor? | | |
| Deployment rework rate | Deploy'ların yüzde kaçı plansız, yani canlıdaki bir hatayı düzeltmek için yapılıyor? | | |

Derste ilk dört metriğe odaklanıyoruz (hız için üç, kararsızlık için change failure rate). DORA 2024'te beşinci olarak
**rework rate**'i ekledi; MTTR'ı da 2023'te sadece deploy kaynaklı hataları kapsayacak şekilde yeniden adlandırdı.

## Performans seviyeleri (kabaca, 2024 ve önceki raporlar)

| Seviye | Deploy sıklığı | Lead time | Recovery |
|---|---|---|---|
| Elite | İstendiğinde, günde birkaç kez | 1 günden az | 1 saatten az |
| High | Günde bir ile haftada bir arası | 1 gün ile 1 hafta arası | 1 günden az |
| Medium | Haftada bir ile ayda bir arası | 1 hafta ile 1 ay arası | 1 gün ile 1 hafta arası |
| Low | Ayda birden seyrek | 1 aydan uzun | 1 haftadan uzun |

> 2025 raporu bu dört seviyeyi artık kullanmıyor. Tabloyu yön bulmak için kullan; asıl karşılaştırmayı ekibin kendi
> geçmişiyle yap. Güncel karşılaştırma için: https://dora.dev/quickcheck

## Değerlendirme
1. En zayıf metrik hangisi? ......................................
2. Bu metriği iyileştirmek için 3 ay içinde yapılabilecek tek değişiklik: ......................................
3. İyileşmeyi nasıl ölçeceksin (hangi araç, hangi rapor)? ......................................

## Basit ölçüm ipuçları
```bash
# Son 90 günde main'e kaç merge olmuş? (deploy sıklığı için kaba bir gösterge)
git log --merges --since="90 days ago" --oneline origin/main | wc -l

# Bir commit'in tarihi ile production tag'inin tarihi arasındaki fark (lead time)
git log -1 --format=%ci <commit-sha>
git log -1 --format=%ci <release-tag>
```

Her deploy'u kaydedip metrikleri otomatik hesaplayan tablo sürümü, kursun ek materyallerinde:
"Ders 1 - DORA Metrikleri Ölçüm Çalışma Sayfası".
