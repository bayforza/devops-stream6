# Ders 7: Kubernetes'te Workload Yönetimi, Ölçekleme ve Scheduling

**Tarih:** 8 Nisan · **Süre:** 1,5 saat · **Ön koşul:** Ders 6'daki cluster ve `gorev` namespace'i

## Hedefler
- Deployment ile kesintisiz güncelleme ve rollback yapmak
- Liveness/readiness probe'larının farkını görmek
- HPA ile otomatik ölçeklemeyi izlemek
- Scheduling kurallarıyla pod'ları doğru node'lara yerleştirmek

## Uygulama
```bash
# Ders 6'daki tek pod'u kaldır, Deployment'a geç
kubectl delete pod gorev-api-tek -n gorev --ignore-not-found
kubectl apply -f ders-07-workload-olcekleme/manifests/
kubectl get pods -n gorev -o wide -l app=gorev-api     # 3 pod, farklı node'larda

# metrics-server (kind'da kubelet sertifikası self-signed olduğu için --kubelet-insecure-tls gerekir)
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl -n kube-system patch deploy metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
kubectl top nodes

# HPA'yı yük altında izle
kubectl get hpa -n gorev -w          # terminal 1
bash ders-07-workload-olcekleme/yuk-testi.sh   # terminal 2

# Rolling update ve rollback
make build TAG=v2 && make load TAG=v2
kubectl set image deploy/gorev-api api=gorev-api:v2 -n gorev
kubectl rollout status deploy/gorev-api -n gorev
kubectl set image deploy/gorev-api api=gorev-api:yok -n gorev    # bozuk sürüm: ImagePullBackOff
kubectl rollout undo deploy/gorev-api -n gorev

# Yüksek erişilebilirlik testi: bir worker'ı boşalt, servis kesilmesin
# izleyici control-plane'de çalışır; boşaltılan worker'da olsaydı drain onu silmeyi reddederdi
kubectl run izleyici -n gorev --rm -it --restart=Never --image=busybox:1.37 \
  --overrides='{"spec":{"nodeName":"devops-lab-control-plane"}}' -- \
  sh -c 'while true; do wget -q -O- http://gorev-api/health || echo HATA; sleep 0.5; done'   # terminal 1
kubectl drain devops-lab-worker --ignore-daemonsets --delete-emptydir-data
kubectl uncordon devops-lab-worker
```

> Probe deneyi: Redis'i durdur (`kubectl scale deploy/redis --replicas=0 -n gorev`). Pod'lar yeniden başlamaz
> (liveness sağlam) ama `READY 0/1` olur (readiness `/ready` 503 döner) ve Service onlara trafik göndermez.

## Dosyalar
| Dosya | İçerik |
|---|---|
| [manifests/](manifests) | Redis, Deployment (probe, resource, securityContext), Service, HPA, PDB |
| [scheduling/](scheduling) | nodeSelector, affinity, taint/toleration, DaemonSet örnekleri |
| [scheduling/senaryo-kartlari.md](scheduling/senaryo-kartlari.md) | Atölye: scheduling bulmacası |
| [yuk-testi.sh](yuk-testi.sh) | Cluster içinden yük üretir |
