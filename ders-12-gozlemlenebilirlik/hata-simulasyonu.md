# Uygulama: Hatayı Grafana'da Fark Et, Kök Nedeni Kibana'da Bul

Senaryo: "Yeni sürüm" çıkıyor ve isteklerin bir kısmı hata veriyor. Katılımcılar önce alarmı ve dashboard'u görür,
sonra loglardan nedeni bulur.

## Hazırlık (eğitmen)
```bash
# Gorev API ServiceMonitor açık olarak kurulu olsun
helm upgrade --install gorev-api ders-08-helm-ingress/charts/gorev-api -n gorev \
  -f ders-08-helm-ingress/charts/gorev-api/values-dev.yaml --set metrics.serviceMonitor.enabled=true
kubectl apply -f ders-12-gozlemlenebilirlik/prometheus/gorev-api-alerts.yaml

# Trafik üret (ayrı terminal)
kubectl run trafik -n gorev --rm -it --restart=Never --image=busybox:1.37 -- \
  sh -c 'while true; do wget -q -O- http://gorev-api/todos >/dev/null 2>&1; sleep 0.2; done'
```

## Hatayı başlat ("kötü sürüm")
```bash
helm upgrade gorev-api ders-08-helm-ingress/charts/gorev-api -n gorev --reuse-values \
  --set env.FAIL_RATE=0.3 --set env.EXTRA_LATENCY_MS=700
```
Gecikme neden 700 ms? `GorevApiYavasYanit` p95 0,5 saniyeyi geçince çalışır. Prometheus p95'i histogram bucket'larından
tahmin eder; 400 ms'lik istekler 0,25-0,5 bucket'ına düşer ve tahmin 0,5'i hiç geçemez.

## Katılımcıların adımları
1. **Grafana** (`http://grafana.localtest.me`, admin / lab-grafana) > Gorev API - RED: hata oranı ve p95 ne zaman yükseldi?
2. **Prometheus > Alerts** ya da Alertmanager: `GorevApiYuksekHataOrani` önce Pending, 2 dakika sonra Firing.
   `GorevApiYavasYanit` için `for: 5m` olduğundan o daha geç gelir.
3. **Kibana** (`kubectl -n logging port-forward svc/lab-kb-http 5601`, http://localhost:5601):
   Data view `k8s-*` oluştur, Discover'da sorgula:
   ```
   kubernetes.namespace_name : "gorev" and level : "ERROR"
   ```
   Log satırlarındaki `cause` alanı kök nedeni söylüyor. Hatanın başladığı zaman ile `helm history gorev-api -n gorev`
   çıktısındaki revizyon zamanını karşılaştır.
4. Düzeltme: `helm rollback gorev-api -n gorev`. Dashboard'da toparlanmayı, Alertmanager'da "resolved"ı izle.

## Tartışma
- Alarm hangi metriğe kurulmalı: CPU mu, kullanıcının gördüğü hata oranı mı?
- `for: 2m` neden var? Sıfır olsaydı ne olurdu? (alarm yorgunluğu)
- Bu hatayı production'a çıkmadan hangi pipeline adımı yakalayabilirdi? (canary + otomatik analiz)
