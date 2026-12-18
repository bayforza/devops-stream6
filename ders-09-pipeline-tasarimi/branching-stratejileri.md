# Git Branching Stratejileri

## Trunk-based development
```
main ──●──●──●──●──●──●──►  (her zaman deploy edilebilir)
        \─●─/  \─●─/          kısa ömürlü branch'ler (saatler, en fazla 1-2 gün)
```
- Küçük ve sık merge; yarım kalan işler feature flag arkasında
- Sürekli teslimat ve yüksek deploy sıklığı için uygun
- Güçlü otomatik test ve hızlı code review şart

## GitFlow
```
main     ──●──────────────●──────►  (sadece release'ler)
release      \──●──●──/
develop  ──●──●──●──●──●──●──────►
feature       \──●──●──/
hotfix   main'den açılır, hem main'e hem develop'a merge edilir
```
- Planlı, sürümlü release'ler (kutulu yazılım, mobil uygulama mağazası)
- Uzun ömürlü branch'ler → merge çakışmaları ve geç entegrasyon riski

## Hangisi?
| Durum | Öneri |
|---|---|
| Web/servis, sık deploy, olgun test otomasyonu | Trunk-based |
| Birden fazla sürümü aynı anda desteklemek gerekiyor | GitFlow ya da release branch'leri |
| Yeni başlayan ekip | Trunk-based + PR + branch koruması (GitHub Flow) |

## Branch korumaları (main)
- [ ] Doğrudan push yasak, sadece PR
- [ ] En az 1 onay; kod sahibi (CODEOWNERS) onayı
- [ ] CI başarılı olmadan merge yok (required status checks)
- [ ] Branch güncel olmalı (up-to-date before merge)
- [ ] Force push ve branch silme kapalı
- [ ] İmzalı commit (isteğe bağlı)

## Commit mesajları (Conventional Commits)
```
feat: görev listesine sayfalama ekle
fix: boş başlıkta 500 yerine 422 dön
chore(ci): trivy sürümünü güncelle
```
SemVer etiketlerini ve changelog'u otomatik üretmeyi kolaylaştırır.
