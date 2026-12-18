# Aynı chart'ı AKS'e kurmak (eğitmen demosu)

```bash
RG=rd-aks-rg; AKS=rd-aks; ACR=rdacr<benzersiz>; LOC=germanywestcentral
az group create -n $RG -l $LOC
az acr create -g $RG -n $ACR --sku Basic
az aks create -g $RG -n $AKS --node-count 2 --node-vm-size Standard_B2s \
  --attach-acr $ACR --generate-ssh-keys --enable-managed-identity
az aks get-credentials -g $RG -n $AKS
kubectl get nodes

# İmajı ACR'de build et (yerel Docker gerekmez)
az acr build -r $ACR -t gorev-api:1.0.0 app

# Ingress controller + cert-manager (README'deki komutlar) sonra:
helm upgrade --install gorev-api ders-08-helm-ingress/charts/gorev-api -n gorev --create-namespace \
  -f ders-08-helm-ingress/charts/gorev-api/values-prod.yaml \
  --set image.repository=$ACR.azurecr.io/gorev-api --set image.tag=1.0.0 \
  --set postgresql.enabled=true --set externalDatabase.existingSecret= \
  --set ingress.host=gorev.<alan-adin> --set metrics.serviceMonitor.enabled=false

# EKS karşılığı (eksctl ile):
# eksctl create cluster --name rd-eks --region eu-central-1 --nodes 2 --node-type t3.medium

# Temizlik: saatlik ücretlendirme sürüyor, demo biter bitmez sil
az group delete -n $RG --yes --no-wait
```

## Yönetilen Kubernetes karşılaştırması
| | AKS | EKS | OpenShift |
|---|---|---|---|
| Control plane ücreti | Free tier var, Standard tier ücretli | Cluster başına saatlik ücret | Lisans / abonelik |
| Kimlik | Entra ID entegrasyonu | IAM, EKS Pod Identity | Kendi OAuth'u, RBAC |
| Ingress | Uygulama yönlendirme eklentisi ya da kendi controller'ın | AWS Load Balancer Controller | Route nesnesi (yerleşik) |
| Güvenlik varsayılanları | Kubernetes varsayılanları | Kubernetes varsayılanları | Daha katı (SCC, root'suz konteyner zorunlu) |
| Kurulum | `az aks create` | `eksctl` / Terraform | Installer, ROSA / ARO |

> Eğitmen notu: Fiyat ve tier bilgileri değişiyor; dersten önce güncel fiyat sayfalarını kontrol et.
