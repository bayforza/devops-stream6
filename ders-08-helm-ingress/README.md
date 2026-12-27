# Ders 8: Helm ve Ingress ile Uygulamaları Yayına Almak

**Tarih:** 13 Nisan · **Süre:** 1,5 saat · **Ön koşul:** Ders 6'daki kind cluster (80/443 port eşlemeli)

## Hedefler
- Uygulamayı Helm chart'ıyla paketleyip dev/staging/prod'a aynı şablonla deploy etmek
- `upgrade`, `rollback` ve release geçmişini kullanmak
- Ingress ve TLS ile uygulamayı güvenli şekilde dışarı açmak

## Chart yapısı
```
charts/gorev-api/
  Chart.yaml               chart ve uygulama sürümü
  values.yaml              varsayılanlar
  values-dev.yaml          dev farkları (1 replika, ingress açık)
  values-staging.yaml
  values-prod.yaml         HPA, yönetilen DB, Let's Encrypt
  templates/               deployment, service, ingress, hpa, pdb, configmap, postgresql, redis, servicemonitor
```

## Uygulama

### 1. Ders 7'deki düz YAML'ları kaldır
```bash
kubectl delete -f ders-07-workload-olcekleme/manifests/ --ignore-not-found
```

### 2. Ingress controller ve cert-manager
```bash
# Ingress NGINX (kind için hazır manifest)
kubectl apply -f https://kind.sigs.k8s.io/examples/ingress/deploy-ingress-nginx.yaml
kubectl wait -n ingress-nginx --for=condition=ready pod -l app.kubernetes.io/component=controller --timeout=180s

# cert-manager
helm repo add jetstack https://charts.jetstack.io && helm repo update
helm upgrade --install cert-manager jetstack/cert-manager -n cert-manager --create-namespace --set crds.enabled=true
kubectl apply -f ders-08-helm-ingress/cert-manager/lab-ca-issuer.yaml
```

> **Ingress NGINX sadece lab için:** Kubernetes topluluğunun ingress-nginx controller'ı Mart 2026'da emekliye ayrıldı
> ve artık güvenlik yaması almıyor. Kavramları öğrenmek için yerel lab'da kullanıyoruz; production'da bakımı süren bir
> controller (Traefik, Contour, F5 NGINX vb.) ya da **Gateway API** seç. Ingress API'sinin kendisi desteklenmeye devam
> ediyor; chart'ta sadece `ingress.className` değerini değiştirmek yeterli.

### 3. Chart'ı incele ve kur
```bash
helm lint ders-08-helm-ingress/charts/gorev-api
helm template t ders-08-helm-ingress/charts/gorev-api -f ders-08-helm-ingress/charts/gorev-api/values-dev.yaml | less
make helm-dev                         # imajı yükler ve dev değerleriyle kurar
kubectl get pods,ingress,certificate -n gorev
curl -k https://gorev-dev.localtest.me/ready
```

### 4. Upgrade, bozuk sürüm, rollback
```bash
helm upgrade gorev-api ders-08-helm-ingress/charts/gorev-api -n gorev \
  -f ders-08-helm-ingress/charts/gorev-api/values-dev.yaml --set image.tag=yok   # bozuk sürüm
helm history gorev-api -n gorev
helm rollback gorev-api 1 -n gorev
```

### 5. AKS'e aynı chart
[aks/README.md](aks/README.md) (canlı demo; maliyet çıkarır, sonunda sil).

## Mini görev
Chart'a `resources.limits.cpu` için bir değişken ekle, `values-staging.yaml` ile staging ortamını ayrı bir
namespace'e kur (`-n gorev-staging`) ve upgrade sonrası `helm history` çıktısını paylaş.
