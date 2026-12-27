# Ders 12 - Prometheus Alert Kuralları ve Grafana Dashboard'u

HTTP servisleri için RED yöntemiyle (istek hızı, hata, süre) hazırlanmış alarm kuralları ve dashboard. Ders reposundaki
Gorev API'nin metrikleriyle olduğu gibi çalışır; kendi uygulamanda metrik adlarını eşleştirmen yeterli.

| Dosya | Nerede kullanılır |
|---|---|
| `prometheus/kurallar.yml` | Doğrudan Prometheus (`rule_files`) |
| `prometheus/prometheusrule.yaml` | Aynı kurallar, kube-prometheus-stack (Operator) için |
| `prometheus/kurallar-test.yml` | Kuralların birim testi (`promtool test rules`) |
| `grafana/servis-red-dashboard.json` | Grafana > Dashboards > New > Import |

## Beklenen metrikler
| Metrik | Tip | Etiketler |
|---|---|---|
| `http_requests_total` | counter | `status` (200, 404, 500...), `path` |
| `http_request_duration_seconds` | histogram | `path` |
| `up`, `kube_pod_container_status_restarts_total`, `container_memory_working_set_bytes`, `kubelet_volume_stats_*` | | kube-prometheus-stack ile hazır gelir |

`namespace` etiketini Prometheus, Kubernetes keşfinden kendisi ekler. Uygulaman farklı adlar kullanıyorsa (ör. `code`
etiketi, `http_server_requests_seconds` metriği) dosyalarda ara-değiştir yap.

## Yükleme
```bash
# Kurallar
promtool check rules prometheus/kurallar.yml
promtool test rules prometheus/kurallar-test.yml
kubectl apply -f prometheus/prometheusrule.yaml

# Dashboard'u kodla yükle: Grafana sidecar'ı bu etiketi taşıyan ConfigMap'leri okur
kubectl -n monitoring create configmap servis-red --from-file=grafana/servis-red-dashboard.json
kubectl -n monitoring label configmap servis-red grafana_dashboard=1
```
Prometheus kuralı görmüyorsa: kube-prometheus-stack varsayılan olarak sadece kendi release etiketini taşıyan
PrometheusRule'ları alır. Ya `release: <release-adi>` etiketi ekle ya da kurulumda
`prometheus.prometheusSpec.ruleSelectorNilUsesHelmValues=false` ver.

## Alarmlar
| Alarm | Koşul | Önem | İlk bakılacak yer |
|---|---|---|---|
| `YuksekHataOrani` | 5xx oranı 5 dk boyunca > %5 | critical | Son deploy, uygulama logları |
| `YavasYanit` | p95 10 dk boyunca > 500 ms | warning | Veritabanı, dış servisler, CPU |
| `HedefErisilemiyor` | `up == 0`, 5 dk | critical | Pod durumu, Service ve ServiceMonitor |
| `PodSurekliYenidenBasliyor` | 15 dk içinde 3'ten fazla restart | warning | `kubectl logs --previous` |
| `BellekLimitineYakin` | Kullanım limitin > %90'ı, 10 dk | warning | Bellek sızıntısı, limit değeri |
| `DiskDoluyor` | Bu hızla 24 saat içinde dolacak | warning | PVC boyutu, log/veri temizliği |

## Kendi alarmını yazarken
- [ ] Kullanıcının hissettiği belirtiye alarm kur (hata, gecikme); CPU gibi nedenler dashboard'da dursun
- [ ] `for` ile kısa dalgalanmaları ele
- [ ] Trafik çok azken oran yanıltıcıdır: en az istek hızı koşulu ekle
- [ ] Her alarmın sahibi ve yapılacak ilk işi yazılı (`runbook_url`)
- [ ] Alarm gelince yapılacak bir şey yoksa alarmı sil
- [ ] Eşikleri kendi hedeflerine (SLO) göre değiştir; buradaki sayılar başlangıç değeri
