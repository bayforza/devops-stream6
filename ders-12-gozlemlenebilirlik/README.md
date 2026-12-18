# Ders 12: Gözlemlenebilirlik: Prometheus, Grafana ve ELK Stack ile İzleme ve Loglama

**Tarih:** 27 Nisan · **Süre:** 1,5 saat · **Ön koşul:** Ders 8'deki cluster, Docker'a en az 8 GB bellek

## Hedefler
- Prometheus ve Grafana ile metrik tabanlı izleme ve alarm kurmak
- ELK (Elasticsearch + Fluent Bit + Kibana) ile merkezi loglama yapmak
- Simüle edilen bir hatayı metrikten fark edip loglardan kök nedenini bulmak

## Uygulama neyi sağlıyor?
- `GET /metrics`: `http_requests_total`, `http_request_duration_seconds` (histogram), `gorev_cache_hits_total`
- stdout'a tek satır JSON log: `level`, `msg`, `path`, `status`, `duration_ms`, `cause`
- `FAIL_RATE` / `EXTRA_LATENCY_MS` ortam değişkenleriyle hata ve gecikme simülasyonu

## Kurulum (dersten önce)
```bash
# Metrikler
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts && helm repo update
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace \
  -f ders-12-gozlemlenebilirlik/prometheus/kube-prometheus-stack-values.yaml
kubectl -n monitoring create configmap gorev-api-dashboard --from-file=ders-12-gozlemlenebilirlik/grafana/gorev-api-dashboard.json
kubectl -n monitoring label configmap gorev-api-dashboard grafana_dashboard=1

# Loglar (yeterli bellek yoksa bu kısmı eğitmen demosu olarak yap)
helm repo add elastic https://helm.elastic.co && helm repo add fluent https://fluent.github.io/helm-charts && helm repo update
helm upgrade --install elastic-operator elastic/eck-operator -n elastic-system --create-namespace
kubectl apply -f ders-12-gozlemlenebilirlik/logging/eck-elasticsearch-kibana.yaml
# şifre secret'ı ve Fluent Bit: logging/fluent-bit-values.yaml içindeki adımlar
```

## Dosyalar
| Dosya | İçerik |
|---|---|
| [prometheus/kube-prometheus-stack-values.yaml](prometheus/kube-prometheus-stack-values.yaml) | Prometheus, Alertmanager, Grafana ayarları |
| [prometheus/gorev-api-alerts.yaml](prometheus/gorev-api-alerts.yaml) | Hata oranı, gecikme, pod yok, restart alarmları |
| [prometheus/mini-gorev-alert.yaml](prometheus/mini-gorev-alert.yaml) | Mini görev şablonu |
| [grafana/gorev-api-dashboard.json](grafana/gorev-api-dashboard.json) | RED dashboard'u (ek materyal) |
| [logging/](logging) | ECK ile Elasticsearch + Kibana, Fluent Bit değerleri |
| [hata-simulasyonu.md](hata-simulasyonu.md) | Dersin ana uygulaması |

## Faydalı PromQL
```promql
sum(rate(http_requests_total{namespace="gorev"}[1m]))                                 # istek/sn
sum(rate(http_requests_total{status=~"5.."}[5m])) / sum(rate(http_requests_total[5m])) # hata oranı
histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket[5m]))) # p95
```

## Mini görev
`prometheus/mini-gorev-alert.yaml` şablonuyla kendi alarm kuralını yaz, uygula ve `FAIL_RATE` / `EXTRA_LATENCY_MS`
ile tetikle. Firing durumundaki alarmın ekran görüntüsünü paylaş.
