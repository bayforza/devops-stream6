# Ödev 2: Kubernetes'e Otomatik Deploy Eden CI/CD Pipeline'ı

**Veriliş:** Ders 10 (20 Nisan) · **Teslim:** Ders 13'ten önce, eğitmenin duyurduğu tarih · **Geri bildirim:** 7 gün içinde

## Görev
Örnek uygulama (ya da kendi uygulaman) için **Build → Test → Scan → Deploy** aşamalarından oluşan bir
Jenkins pipeline'ı kur ve uygulamayı Helm chart ile Kubernetes'e (kind yeterli) deploy et.

## Kabul kriterleri
- [ ] Declarative Jenkinsfile repoda; agent'lar Kubernetes pod'u olarak çalışıyor
- [ ] Test stage'i birim testleri çalıştırıyor ve sonuçları Jenkins'te gösteriyor (`junit`)
- [ ] Trivy taraması CRITICAL bulguda pipeline'ı durduruyor
- [ ] İmaj git SHA tag'iyle registry'ye gönderiliyor
- [ ] Uygulama Helm chart ile deploy ediliyor; `helm history` en az iki sürüm gösteriyor
- [ ] Kırık bir testte deploy olmadığı kanıtlanmış (ekran görüntüsü)
- [ ] Credential'lar Jenkins Credentials'ta; Jenkinsfile'da düz metin şifre yok

## Teslim
Fork'unda `odev-2/` klasörü:
- `Jenkinsfile`, Helm chart (ya da kullandığın chart'a referans ve values dosyaları)
- Başarılı ve kırık pipeline çalışmalarının ekran görüntüleri / konsol çıktıları
- `README.md`: mimari çizim (basit kutu-ok yeterli), kurulum adımları, karşılaştığın sorunlar

## Puanlama (100)
| Ölçüt | Puan |
|---|---|
| Pipeline yapısı ve stage'lerin doğruluğu | 30 |
| Güvenlik: tarama kapısı, credential yönetimi | 20 |
| Helm ile deploy ve sürüm geçmişi | 20 |
| Hata durumunun yönetimi (kırık test) | 15 |
| Dokümantasyon | 15 |

## Bonus (+15)
Deploy'u doğrudan `helm upgrade` yerine **Argo CD** ile yap: pipeline GitOps reposundaki tag'i güncellesin,
Argo CD senkronize etsin.
