# DevOps ve CI/CD Eğitimi (Robot Dreams, Stream 6) - Örnek Repo

Bu repo, 13 ders boyunca tek bir örnek uygulamanın (**Gorev API**) koddan production'a
yolculuğunu adım adım kurar. Her dersin klasöründe o dersin demo dosyaları, uygulama
adımları ve mini görevi var.

> Önce [Lab kurulum rehberi](docs/lab-kurulum-rehberi.md)'ni tamamla, sonra `make kontrol` çalıştır.

## Örnek uygulama

`app/` klasöründe küçük bir REST API: Python 3.13 + FastAPI, PostgreSQL, Redis önbelleği.

| Uç nokta | Açıklama |
|---|---|
| `GET /health` | Liveness: süreç ayakta mı |
| `GET /ready` | Readiness: PostgreSQL ve Redis hazır mı |
| `GET /metrics` | Prometheus metrikleri (RED) |
| `GET/POST /todos`, `GET/PATCH/DELETE /todos/{id}` | Görev listesi |

`DATABASE_URL` ve `REDIS_URL` verilmezse uygulama bellekte çalışır; Ders 4'te tek başına denemek için
bu yeterli. `FAIL_RATE` ve `EXTRA_LATENCY_MS` Ders 12'de hata ve gecikme simülasyonu için.

## Ders haritası

| # | Tarih | Ders | Klasör | Uygulamanın durumu |
|---|---|---|---|---|
| 1 | 18 Mart | DevOps dönüşümü, DORA, değer akışı | [ders-01](ders-01-devops-donusumu) | Yol haritası |
| 2 | 23 Mart | Terraform ile IaC | [ders-02](ders-02-terraform) | AWS VPC + EC2 |
| 3 | 25 Mart | AWS ve Azure'da bulut altyapısı | [ders-03](ders-03-bulut-aws-azure) | Aynı sunucu Azure'da |
| 4 | 30 Mart | VM'den konteynere: Docker | [ders-04](ders-04-docker) | `app/Dockerfile` |
| 5 | 1 Nisan | Compose, registry, imaj güvenliği | [ders-05](ders-05-compose-registry) | API + PostgreSQL + Redis |
| 6 | 6 Nisan | Kubernetes mimarisi | [ders-06](ders-06-kubernetes-mimari) | kind cluster, Pod, PVC |
| 7 | 8 Nisan | Workload, ölçekleme, scheduling | [ders-07](ders-07-workload-olcekleme) | Deployment + HPA |
| 8 | 13 Nisan | Helm ve Ingress | [ders-08](ders-08-helm-ingress) | Helm chart + TLS |
| 9 | 15 Nisan | Pipeline tasarımı, branching | [ders-09](ders-09-pipeline-tasarimi) | GitHub Actions / Azure DevOps |
| 10 | 20 Nisan | Jenkins CI + Argo CD GitOps | [ders-10](ders-10-jenkins-argocd) | Uçtan uca pipeline |
| 11 | 22 Nisan | Ansible | [ders-11](ders-11-ansible) | Nginx sunucuları |
| 12 | 27 Nisan | Prometheus, Grafana, ELK | [ders-12](ders-12-gozlemlenebilirlik) | Alarm + merkezi log |
| 13 | 29 Nisan | Final: proje sunumları | [ders-13](ders-13-final) | Portföy |

**Ödevler:** [Ödev 1](ders-05-compose-registry/odev-1.md) (Ders 5 sonrası) ·
[Ödev 2](ders-10-jenkins-argocd/odev-2.md) (Ders 10 sonrası)

## Hızlı başlangıç

```bash
make kontrol      # lab araçlarının kurulu olduğunu kontrol eder
make test         # uygulamanın birim testleri
make up           # Ders 5: API + PostgreSQL + Redis (Docker Compose)
make cluster      # Ders 6: kind ile yerel Kubernetes cluster
make help         # tüm komutlar
```

## Ek materyaller

Kendi projelerine uyarlayabileceğin genel şablonlar: [ek-materyaller/](ek-materyaller). Terraform modülü, Kubernetes
manifestleri, Helm chart iskeleti, pipeline iskeletleri, GitOps reposu, Ansible rolü, alarm kuralları ve dashboard.

## Repo nasıl kullanılır

- Bu repoyu kendi GitHub hesabına **fork**'la; ödevler ve final projesi kendi fork'unda ilerler.
- Her dersin klasörü kendi başına okunabilir. Önceki derslerin çıktısı gerekiyorsa README'de yazar.
- Her dersin sonunda eğitmen reposunda `ders-NN` etiketi (tag) bulunur: `git checkout ders-05`
  ile o dersin bittiği ana dönebilirsin.
- Bulut kaynakları (Ders 2, 3, 8) ücret çıkarabilir. Her uygulamanın sonunda `terraform destroy`
  ya da cluster silme adımını atlama.

## Klasör yapısı

```
app/                     örnek uygulama, testler, Dockerfile
docs/                    lab kurulum rehberi ve ortak dokümanlar
ders-01 ... ders-13/     ders ders demo ve uygulama dosyaları
ek-materyaller/          kendi projende kullanabileceğin genel şablonlar
scripts/                 lab kontrol ve yardımcı betikler
.github/workflows/       repo'nun kendi CI'ı (test + imaj build + Trivy)
```
