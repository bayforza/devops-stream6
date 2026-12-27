# CI/CD Pipeline Tasarım Kontrol Listesi

## Mutlaka olması gereken aşamalar
| # | Aşama | Neyi garanti eder | Başarısızsa |
|---|---|---|---|
| 1 | Lint ve format | Kod stili ve basit hatalar | Merge yok |
| 2 | Birim testler | Davranış bozulmadı | Merge yok |
| 3 | Statik analiz ve gizli bilgi taraması | Kod kalitesi, repoda şifre yok | Merge yok |
| 4 | Build | Tek, değişmez bir artifact | Durur |
| 5 | Güvenlik taraması (bağımlılık, imaj, IaC) | Kabul edilmeyen bilinen açık yok | Durur, imaj yayınlanmaz |
| 6 | Yayınlama | Artifact sürümlü olarak registry'de | Durur |
| 7 | Staging deploy ve duman testi | Artifact gerçek ortamda açılıyor | Production'a geçilmez |
| 8 | Production deploy | Kontrollü çıkış (onay ya da canary) | Otomatik geri dönüş |
| 9 | Deploy sonrası doğrulama | Hata oranı ve gecikme normal | Geri dönüş ve bildirim |

Sıfırdan başlıyorsan 1, 2, 4, 6 ve 7 ile başla; diğerlerini sırayla ekle. Aşağıdaki liste her aşamanın ayrıntısı içindir.

## Tetikleme ve hız
- [ ] PR'da CI otomatik çalışıyor, main'e merge'de CD tetikleniyor
- [ ] PR geri bildirimi 10 dakikanın altında
- [ ] Bağımlılık cache'i ve paralel job'lar kullanılıyor
- [ ] Sadece değişen bileşenler build ediliyor (monorepo'da path filtreleri)

## Kalite kapıları
- [ ] Lint ve birim testler
- [ ] Statik analiz (SonarQube vb.) ve kalite eşiği
- [ ] Bağımlılık ve imaj güvenlik taraması (Trivy, Dependabot)
- [ ] IaC taraması (Checkov ya da `trivy config`; tfsec artık Trivy'nin parçası)
- [ ] Gizli bilgi taraması (gitleaks)
- [ ] Hangi bulgu pipeline'ı kırar, hangisi uyarı verir: yazılı ve ekipçe kabul edilmiş

## Artifact
- [ ] İmaj bir kez build edilir, ortamlar arasında aynı imaj taşınır (rebuild yok)
- [ ] Değiştirilemez tag (git SHA); `latest` yok
- [ ] Artifact'te sürüm bilgisi (label, `/` uç noktası)
- [ ] SBOM ve imza (cosign) isteğe bağlı

## Deploy
- [ ] Ortam bazlı konfigürasyon koddan ayrı (Helm values, GitOps repo)
- [ ] Production için onay (environment protection / approval)
- [ ] Deployment stratejisi seçilmiş (rolling, blue/green, canary) ve rollback yolu test edilmiş
- [ ] Deploy sonrası smoke test ve otomatik rollback koşulu

## Güvenlik ve erişim
- [ ] Secret'lar pipeline aracının secret deposunda; loglarda maskeleniyor
- [ ] Bulut erişimi uzun ömürlü anahtar yerine OIDC / workload identity ile
- [ ] Üçüncü taraf action ve imajlar sabit sürümde: action'lar tam commit SHA'sı ile, araç imajları `latest` değil
- [ ] Fork'tan gelen PR'lar secret'lara erişemiyor
- [ ] Pipeline tanımı da code review'dan geçiyor
- [ ] En az yetki: deploy hesabı sadece ilgili namespace/kaynak grubuna yazabiliyor

## Gözlemlenebilirlik
- [ ] Deploy'lar izleme aracında işaretleniyor (annotation)
- [ ] DORA metrikleri pipeline verisinden ölçülüyor
- [ ] Pipeline başarısızlıkları ekip kanalına bildiriliyor

## Atölye tasarım kartı
| Soru | Kararımız | Gerekçe |
|---|---|---|
| Branching stratejisi | | |
| PR'da hangi aşamalar çalışır? | | |
| Hangi bulgu pipeline'ı kırar? | | |
| Deployment stratejisi | | |
| Production onayını kim, nerede verir? | | |
| Geri dönüş nasıl yapılır, kaç dakika sürer? | | |
