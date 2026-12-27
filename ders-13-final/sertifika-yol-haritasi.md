# DevOps Sertifika Yol Haritası

> Aralık 2026 itibarıyla kontrol edildi. Sınav kodları, ücretler ve sürümler değişiyor; kayıt olmadan önce bağlantıdaki
> resmi sayfaya bak.

## Hedef role göre öneri
| Hedef rol | Önerilen sıra |
|---|---|
| Junior DevOps / Cloud | AWS Certified Cloud Practitioner ya da Azure Fundamentals (AZ-900) → Terraform Associate → CKAD |
| DevOps / Platform Engineer | CKA → Terraform Associate → kullandığın bulutun DevOps sertifikası (aşağıdaki Azure notuna bak) → CKS |
| Kubernetes odaklı | KCNA (isteğe bağlı) → CKAD ya da CKA → CKS |
| GitOps / CD odaklı | CGOA → CAPA (Argo) → CKA |
| SRE / Gözlemlenebilirlik | CKA → PCA (Prometheus) → OTCA (OpenTelemetry) |

Tek bir sertifika seçeceksen: işinde Kubernetes varsa **CKA**, altyapı kodu yazıyorsan **Terraform Associate**.

## Sertifikalar
| Sertifika | Ne ölçer | Format | Bu kursta karşılığı |
|---|---|---|---|
| [CKA](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/) | Cluster yönetimi, ağ, depolama, sorun giderme | Terminalde uygulamalı, 2 saat; 2 yıl geçerli, 1 tekrar hakkı dahil | Ders 6-8 |
| [CKAD](https://www.cncf.io/training/) | Uygulama geliştirici gözüyle Kubernetes | Terminalde uygulamalı | Ders 6-8 |
| [CKS](https://www.cncf.io/training/) | Kubernetes güvenliği; önce CKA gerekir | Terminalde uygulamalı | Ders 5, 7 |
| [Terraform Associate (004)](https://developer.hashicorp.com/certifications/terraform-associate) | IaC kavramları, Terraform iş akışı | Çoktan seçmeli, 1 saat; 2 yıl geçerli | Ders 2-3 |
| [AWS DevOps Engineer Professional](https://aws.amazon.com/certification/certified-devops-engineer-professional/) | AWS'de CI/CD, IaC, izleme | Çoktan seçmeli, 3 saat; 3 yıl geçerli | Ders 2-3, 9-12 |
| AZ-401 Agentic DevOps Engineer Expert | GitHub, Azure DevOps ve yapay zeka destekli pipeline'lar | Aşağıdaki nota bak | Ders 9-10 |
| [PCA, CGOA, CAPA, OTCA](https://www.cncf.io/training/) | Prometheus, GitOps, Argo, OpenTelemetry | Giriş düzeyi | Ders 10, 12 |

### Azure yolu değişti
- **AZ-400 (DevOps Engineer Expert) 1 Şubat 2027'de kaldırılıyor**
  ([Microsoft'un emekli sınavlar listesi](https://learn.microsoft.com/en-us/credentials/retired-certification-exams)).
  Daha önce alanların sertifikası profillerinde kalır ama yenilenemez.
- Yerine [AZ-401, Agentic DevOps Engineer Expert](https://techcommunity.microsoft.com/blog/skills-hub-blog/new-microsoft-certified-agentic-devops-engineer-expert/4528356)
  geliyor. Aralık 2026'da beta aşamasındaydı; kayıttan önce durumunu ve ön koşullarını Microsoft Learn'den kontrol et.
- AZ-204 (Azure Developer) 31 Temmuz 2026'da kaldırıldı.

## 12 haftalık CKA çalışma planı (haftada 5-6 saat)
| Hafta | Konu |
|---|---|
| 1-2 | Kurstaki Ders 6-7 örneklerini notlara bakmadan yeniden kur |
| 3-4 | Workload, scheduling, ConfigMap / Secret |
| 5-6 | Service, Ingress, Gateway API, NetworkPolicy |
| 7-8 | Depolama; kubeadm ile cluster kurma ve yükseltme; etcd yedeği |
| 9-10 | Sorun giderme: bozulmuş cluster ve pod senaryoları |
| 11 | Süre tutarak deneme sınavı; `kubectl explain` ve resmi dokümanda hızlı arama |
| 12 | Eksikleri kapat, sınava gir |

## Sertifikadan daha önemli olanlar
- Herkese açık bir portföy: bu kursta kurduğun pipeline
- Bir açık kaynak projeye küçük de olsa katkı
- Gerçek bir sorunu çözdüğünü anlatan kısa yazılar (blog, LinkedIn)
- Mülakatta "neden bu aracı seçtin" sorusuna gerekçeli cevap

## Kişisel plan
| Soru | Cevabım |
|---|---|
| Hedeflediğim rol | |
| İlk sertifikam ve sınav tarihim | |
| Haftada ayırabileceğim süre | |
| Portföyüme ekleyeceğim proje | |
