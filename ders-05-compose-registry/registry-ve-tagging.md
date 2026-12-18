# Registry ve Tagging Rehberi

## Tagging stratejisi
| Tag | Örnek | Ne zaman |
|---|---|---|
| Git SHA | `gorev-api:3f2a9c1` | Her CI build'i; izlenebilirlik için en güvenilir |
| SemVer | `gorev-api:1.4.0` | Release'ler |
| Ortam | `gorev-api:staging` | Kaçın: neyin çalıştığı belirsizleşir |
| `latest` | `gorev-api:latest` | Production'da **kullanma**: hangi sürüm olduğu bilinmez, rollback zorlaşır |

```bash
SHA=$(git rev-parse --short HEAD)
docker build -t gorev-api:$SHA app
docker tag gorev-api:$SHA gorev-api:1.0.0
```

## Docker Hub
```bash
docker login
docker tag gorev-api:$SHA <dockerhub-kullanici>/gorev-api:$SHA
docker push <dockerhub-kullanici>/gorev-api:$SHA
```

## AWS ECR
```bash
REGION=eu-central-1
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
aws ecr create-repository --repository-name gorev-api --image-scanning-configuration scanOnPush=true
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ACCOUNT.dkr.ecr.$REGION.amazonaws.com
docker tag gorev-api:$SHA $ACCOUNT.dkr.ecr.$REGION.amazonaws.com/gorev-api:$SHA
docker push $ACCOUNT.dkr.ecr.$REGION.amazonaws.com/gorev-api:$SHA
```

## Azure ACR
```bash
az group create -n rd-acr-rg -l germanywestcentral
az acr create -g rd-acr-rg -n rdacr<benzersiz> --sku Basic
az acr login -n rdacr<benzersiz>
docker tag gorev-api:$SHA rdacr<benzersiz>.azurecr.io/gorev-api:$SHA
docker push rdacr<benzersiz>.azurecr.io/gorev-api:$SHA
```

## Trivy ile tarama
```bash
trivy image gorev-api:$SHA                                   # tüm bulgular
trivy image --severity HIGH,CRITICAL --ignore-unfixed gorev-api:$SHA
trivy image --exit-code 1 --severity CRITICAL gorev-api:$SHA # CI'da kritik varsa kır
trivy image --format json -o trivy-rapor.json gorev-api:$SHA # Ödev 1 teslimi için
trivy config ../app/Dockerfile                               # Dockerfile yanlış yapılandırmaları
```

Düzeltme sırası: taban imajı güncelle → bağımlılık sürümünü yükselt → gereksiz paketi kaldır →
düzeltmesi olmayan bulguyu gerekçesiyle `.trivyignore`'a yaz.
