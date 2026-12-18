# Ders 6: Kubernetes Cluster Mimarisi: Control Plane'den Pod'a

**Tarih:** 6 Nisan · **Süre:** 1,5 saat

## Hedefler
- Control plane ve worker node bileşenlerinin görevlerini açıklamak
- kind ile yerel cluster kurmak
- Pod, Namespace, ConfigMap, Secret ve PVC'yi YAML ile yönetmek

## Demo
```bash
# 1. Cluster
make cluster
kubectl get nodes -o wide
kubectl get pods -n kube-system -o wide        # apiserver, etcd, scheduler, controller-manager, coredns, kube-proxy

# 2. Control plane'e içeriden bak
docker exec -it devops-lab-control-plane ls /etc/kubernetes/manifests   # static pod manifestleri
docker exec -it devops-lab-control-plane crictl ps                       # containerd üzerinde çalışanlar

# 3. Bir apply isteğinin yolculuğu: -v=8 ile API çağrılarını gör
kubectl apply -f ders-06-kubernetes-mimari/manifests/00-namespace.yaml -v=8 2>&1 | grep -E "POST|GET" | head

# 4. Uygulama kaynakları
make load                                        # gorev-api:dev imajını cluster'a yükler
kubectl apply -f ders-06-kubernetes-mimari/manifests/
kubectl get pods,pvc,pv -n gorev
kubectl -n gorev port-forward pod/gorev-api-tek 8000:8000
curl localhost:8000/ready
```

## Dosyalar
| Dosya | İçerik |
|---|---|
| [kind-config.yaml](kind-config.yaml) | 1 control plane + 2 worker, Ingress portları |
| [manifests/](manifests) | Namespace, ConfigMap, Secret, PostgreSQL + PVC, tek Pod |
| [kubectl-cheatsheet.md](kubectl-cheatsheet.md) | Ek materyal |

## Mini görev
[manifests/40-mini-gorev-pvc-pod.yaml](manifests/40-mini-gorev-pvc-pod.yaml) dosyasındaki adımlarla pod silindiğinde
verinin kaldığını göster ve çıktının ekran görüntüsünü paylaş.

## Temizlik
Cluster'ı silme; Ders 7-12'de aynı cluster'ı kullanıyoruz. Bilgisayarı kapatıp açtıysan:
`docker start devops-lab-control-plane devops-lab-worker devops-lab-worker2`.
