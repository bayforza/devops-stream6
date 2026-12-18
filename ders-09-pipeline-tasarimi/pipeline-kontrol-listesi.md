# CI/CD Pipeline Tasarım Kontrol Listesi

## Tetikleme ve hız
- [ ] PR'da CI otomatik çalışıyor, main'e merge'de CD tetikleniyor
- [ ] PR geri bildirimi 10 dakikanın altında
- [ ] Bağımlılık cache'i ve paralel job'lar kullanılıyor
- [ ] Sadece değişen bileşenler build ediliyor (monorepo'da path filtreleri)

## Kalite kapıları
- [ ] Lint ve birim testler
- [ ] Statik analiz (SonarQube vb.) ve kalite eşiği
- [ ] Bağımlılık ve imaj güvenlik taraması (Trivy, Dependabot)
- [ ] IaC taraması (Checkov, tfsec)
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
- [ ] Pipeline tanımı da code review'dan geçiyor
- [ ] En az yetki: deploy hesabı sadece ilgili namespace/kaynak grubuna yazabiliyor

## Gözlemlenebilirlik
- [ ] Deploy'lar izleme aracında işaretleniyor (annotation)
- [ ] DORA metrikleri pipeline verisinden ölçülüyor
- [ ] Pipeline başarısızlıkları ekip kanalına bildiriliyor
