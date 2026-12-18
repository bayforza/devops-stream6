# DORA Metrikleri Çalışma Sayfası

Ekibin için her metriği **tahmin et**, sonra kaynağını yaz (Git geçmişi, CI aracı, ticket sistemi, olay kayıtları).
Kesin veri yoksa sorun değil; amaç nerede durduğunu ve neyi ölçmen gerektiğini görmek.

| Metrik | Soru | Senin ekibin | Veri kaynağı |
|---|---|---|---|
| Deployment frequency | Production'a ne sıklıkla deploy ediyorsunuz? | | |
| Lead time for changes | Bir commit'in production'a çıkması ne kadar sürüyor? | | |
| Change failure rate | Deploy'ların yüzde kaçı hataya, rollback'e ya da hotfix'e yol açıyor? | | |
| Failed deployment recovery time (MTTR) | Hatalı bir deploy'dan sonra servisi ne kadar sürede düzeltiyorsunuz? | | |

## Performans seviyeleri (kabaca)

| Seviye | Deploy sıklığı | Lead time | Recovery |
|---|---|---|---|
| Elite | İstendiğinde, günde birkaç kez | 1 günden az | 1 saatten az |
| High | Günde bir ile haftada bir arası | 1 gün ile 1 hafta arası | 1 günden az |
| Medium | Haftada bir ile ayda bir arası | 1 hafta ile 1 ay arası | 1 gün ile 1 hafta arası |
| Low | Ayda birden seyrek | 1 aydan uzun | 1 haftadan uzun |

> Eğitmen notu: Eşikler ve change failure rate yüzdeleri her yıl yayımlanan DORA raporunda güncelleniyor;
> sunumdan önce en son raporla karşılaştır.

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
