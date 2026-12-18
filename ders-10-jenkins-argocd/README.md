# Ders 10: Jenkins ile CI, Argo CD ile GitOps: Uçtan Uca Pipeline

**Tarih:** 20 Nisan · **Süre:** 1,5 saat · **Ön koşul:** Ders 8'deki cluster (ingress + cert-manager), Docker Hub hesabı

## Hedefler
- Build, test, kod kalitesi ve güvenlik taramasını içeren bir Jenkins pipeline'ı kurmak
- Argo CD ile Git'i tek doğruluk kaynağı yapan GitOps akışını kurmak
- Bir test kırıldığında akışın durduğunu görmek

## Büyük resim
```
git push ─► GitHub ─webhook─► Jenkins (K8s agent pod)
                                 ├─ test + ruff
                                 ├─ SonarQube + kalite eşiği
                                 ├─ docker build
                                 ├─ Trivy (CRITICAL → dur)
                                 ├─ push: docker.io/<kullanici>/gorev-api:<sha>
                                 └─ GitOps reposunda envs/dev image.tag = <sha>
                                                     │
                     Argo CD (cluster içinde) ◄─pull─┘ ─► helm template ─► gorev-dev namespace
```

## Kurulum sırası (dersten önce hazır olsun)
```bash
# 1. GitOps reposu: gitops-repo-sablonu/ içeriğini yeni bir GitHub reposuna koy, <kullanici> alanlarını düzelt
# 2. Jenkins
helm repo add jenkins https://charts.jenkins.io && helm repo update
helm upgrade --install jenkins jenkins/jenkins -n jenkins --create-namespace -f ders-10-jenkins-argocd/jenkins/values.yaml
kubectl -n jenkins port-forward svc/jenkins 8081:8080          # http://localhost:8081
# 3. SonarQube (isteğe bağlı; bellek yetmiyorsa Jenkinsfile'daki iki Sonar stage'ini kapat)
helm repo add sonarqube https://SonarSource.github.io/helm-chart-sonarqube && helm repo update
helm upgrade --install sonarqube sonarqube/sonarqube -n sonarqube --create-namespace -f ders-10-jenkins-argocd/sonarqube/values.yaml
# 4. Argo CD
kubectl create namespace argocd
kubectl apply -n argocd --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -f ders-10-jenkins-argocd/argocd/application-dev.yaml
```

Jenkins'te: **New Item > Multibranch Pipeline**, kaynak olarak fork'unun URL'si, Script Path `ders-10-jenkins-argocd/jenkins/Jenkinsfile`.

> **Webhook notu:** Yerel kind'daki Jenkins'e GitHub dışarıdan ulaşamaz. Lab'da Multibranch'in "Periodically scan"
> ayarını 1 dakika yap ya da build'i elle tetikle. Webhook'u göstermek için bulutta bir Jenkins ya da
> smee.io/ngrok gibi bir tünel kullanılabilir.

## Canlı demo senaryosu
1. `app/src/gorev_api/main.py` içinde `/` cevabına bir alan ekle, push et.
2. Jenkins'te stage'leri izle; sonunda GitOps reposunda yeni commit'i göster.
3. Argo CD arayüzünde `gorev-api-dev`'in OutOfSync → Synced geçişini göster.
4. `curl -k https://gorev-dev.localtest.me/` ile yeni alanı gör.
5. Bir testi bilerek kır, push et: pipeline Test stage'inde durur, imaj ve GitOps reposu değişmez.
6. Drift: `kubectl -n gorev-dev scale deploy/gorev-api-dev --replicas=5`; Argo CD self-heal ile 1'e döndürür.

## Ödev 2
[odev-2.md](odev-2.md): Kubernetes'e otomatik deploy eden CI/CD pipeline'ı.
