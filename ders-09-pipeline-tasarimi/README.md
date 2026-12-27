# Ders 9: CI/CD Pipeline Tasarımı ve Git Branching Stratejileri

**Tarih:** 15 Nisan · **Süre:** 1,5 saat

## Hedefler
- Continuous integration, delivery ve deployment farkını netleştirmek
- Ekibe uygun branching stratejisini seçmek
- Pipeline aşamalarını ve deployment stratejisini gerekçeli tasarlamak
- CI/CD araçlarını karşılaştırmak

## Dosyalar
| Dosya | İçerik |
|---|---|
| [branching-stratejileri.md](branching-stratejileri.md) | Trunk-based ve GitFlow, branch korumaları |
| [pipeline-kontrol-listesi.md](pipeline-kontrol-listesi.md) | Ek materyal + atölye |
| [github-actions/cicd.yml](github-actions/cicd.yml) | Build → test → scan → push → deploy (GitHub Actions) |
| [azure-devops/azure-pipelines.yml](azure-devops/azure-pipelines.yml) | Aynı pipeline'ın Azure DevOps karşılığı |
| [deployment-stratejileri/](deployment-stratejileri) | Blue/green ve canary için Kubernetes örnekleri |
| [../.github/workflows/ci.yml](../.github/workflows/ci.yml) | Bu reponun kendi CI'ı |

## Demo
1. Repo'nun kendi CI'ını aç: bir PR'da test kırıldığında merge'ün nasıl engellendiğini göster.
2. `github-actions/cicd.yml` ile `azure-devops/azure-pipelines.yml` dosyalarını yan yana aç: stage/job/step,
   koşullar, ortam onayları ve secret kullanımının iki araçtaki karşılıkları.
3. Blue/green: `deployment-stratejileri/blue-green.yaml` ile iki sürümü kur, Service selector'ını değiştirerek
   trafiği anında çevir ve geri al.

## Araç karşılaştırması
| | Jenkins | GitHub Actions | GitLab CI | Azure DevOps Pipelines |
|---|---|---|---|---|
| Barındırma | Kendi sunucun | SaaS (+ self-hosted runner) | SaaS / self-managed | SaaS / Server |
| Tanım | Jenkinsfile (Groovy) | YAML | YAML | YAML (+ klasik editör) |
| Güçlü yanı | Esneklik, eklenti ekosistemi | Repo ile entegrasyon, marketplace | Hepsi bir arada DevOps platformu | Kurumsal, Boards/Repos/Artifacts entegrasyonu |
| Zayıf yanı | Bakım, eklenti uyumsuzlukları | Karmaşık akışlarda YAML büyür | Self-managed bakımı | Microsoft ekosistemine bağlılık |

Aynı pipeline'ın üç araçtaki boş iskeleti ve kavram karşılıkları: [../ek-materyaller/ders-10-pipeline-sablonlari](../ek-materyaller/ders-10-pipeline-sablonlari)

## Atölye (25 dk)
Gruplar şu proje için pipeline tasarlar ve [pipeline-kontrol-listesi.md](pipeline-kontrol-listesi.md) ile değerlendirir:

> 6 kişilik bir ekip, günde 10-15 PR, haftada bir release yapan bir mobil bankacılık backend'i. Regülasyon gereği
> production deploy'ları onaylı olmalı, her sürüm geri izlenebilmeli. Hedef: haftada bir release'ten günde birkaç
> release'e geçmek.

Her grup şunları sunar: branching stratejisi, pipeline aşamaları, hangi aşamada ne kırılır, deployment stratejisi,
production onayı nasıl verilir.
