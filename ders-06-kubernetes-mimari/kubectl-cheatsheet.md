# kubectl Cheat Sheet

## Bağlam ve namespace
```bash
kubectl config get-contexts
kubectl config use-context kind-devops-lab
kubectl config set-context --current --namespace=gorev
```

## Görüntüleme
```bash
kubectl get nodes -o wide
kubectl get pods -A                         # tüm namespace'ler
kubectl get pods -n gorev -o wide --show-labels
kubectl get all -n gorev
kubectl describe pod <pod> -n gorev         # Events bölümü sorun çözmenin ilk adresi
kubectl get events -n gorev --sort-by=.lastTimestamp
kubectl get pod <pod> -o yaml
kubectl explain deployment.spec.strategy    # alan dokümantasyonu
kubectl get pods -l app=gorev-api           # etikete göre filtrele
kubectl get deploy gorev-api -o jsonpath='{.spec.template.spec.containers[0].image}'   # tek bir alan
```

## Uygulama ve değiştirme
```bash
kubectl apply -f dosya.yaml                 # declarative
kubectl apply -f klasor/                    # klasördeki tüm manifestler
kubectl diff -f dosya.yaml                  # uygulamadan önce farkı gör
kubectl delete -f dosya.yaml
kubectl create deployment web --image=nginx --dry-run=client -o yaml > web.yaml   # iskelet üret
```

## Hata ayıklama
```bash
kubectl logs <pod> -n gorev [-f] [--previous] [-c container]
kubectl exec -it <pod> -n gorev -- sh
kubectl port-forward svc/gorev-api 8000:80 -n gorev
kubectl run tmp --rm -it --image=busybox:1.37 -- sh   # cluster içinden test
kubectl top pods -n gorev                   # metrics-server gerekir
kubectl debug -it <pod> -n gorev --image=busybox:1.37 --target=api   # shell'i olmayan imaj için
kubectl get endpointslices -n gorev         # Service hangi pod'lara gidiyor?
kubectl auth can-i create deployments -n gorev   # yetkim var mı?
```

## Deployment yönetimi
```bash
kubectl scale deploy/gorev-api --replicas=5 -n gorev
kubectl set image deploy/gorev-api api=gorev-api:v2 -n gorev
kubectl rollout status deploy/gorev-api -n gorev
kubectl rollout history deploy/gorev-api -n gorev
kubectl rollout undo deploy/gorev-api -n gorev
```

## Node işlemleri
```bash
kubectl cordon <node>                       # yeni pod alma
kubectl drain <node> --ignore-daemonsets --delete-emptydir-data
kubectl uncordon <node>
kubectl taint nodes <node> ozel=evet:NoSchedule
kubectl label nodes <node> disk=ssd
```

## Secret ve ConfigMap
```bash
kubectl create secret generic gorev-db --from-literal=SIFRE=degistir -n gorev
kubectl get secret gorev-db -n gorev -o jsonpath='{.data.SIFRE}' | base64 -d
kubectl create configmap ayarlar --from-file=ayarlar.json -n gorev
kubectl rollout restart deploy/gorev-api -n gorev   # env olarak verilen ConfigMap değişince pod'ları yenile
```

## Kısaltmalar
`po` pod · `svc` service · `deploy` deployment · `rs` replicaset · `sts` statefulset · `ds` daemonset · `cm` configmap ·
`ing` ingress · `ns` namespace · `pvc` persistentvolumeclaim · `hpa` horizontalpodautoscaler · `no` node

```bash
alias k=kubectl
source <(kubectl completion bash)           # zsh: source <(kubectl completion zsh)
```

## Sorun çözme sırası
1. `kubectl get pods`: durum ne? (aşağıdaki tablo)
2. `kubectl describe pod`: Events bölümünde ne yazıyor?
3. `kubectl logs` (yeniden başladıysa `--previous`): uygulama ne diyor?
4. Pod sağlıklı ama erişilmiyorsa: `kubectl get endpointslices` boş mu? Boşsa Service selector'ı ya da readiness hatalı.
5. `kubectl port-forward` ile pod'a doğrudan bağlan: sorun uygulamada mı, ağda mı?

## Sık görülen pod durumları
| Durum | Muhtemel neden |
|---|---|
| `ImagePullBackOff` | İmaj adı/tag yanlış, registry erişimi yok, kind'a `kind load` yapılmamış |
| `CrashLoopBackOff` | Uygulama açılırken çöküyor: `kubectl logs --previous` |
| `Pending` | Kaynak yetersiz, PVC bağlanamadı, nodeSelector/taint uyuşmuyor |
| `CreateContainerConfigError` | Olmayan ConfigMap/Secret'a referans |
| `OOMKilled` | Bellek limiti düşük ya da uygulamada bellek sızıntısı |
| `Running` ama `READY 0/1` | Readiness probe başarısız; Service bu pod'a trafik göndermez |
