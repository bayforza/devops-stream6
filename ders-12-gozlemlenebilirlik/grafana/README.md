# Grafana dashboard'u

`gorev-api-dashboard.json` RED panellerini içerir. İki yükleme yolu:

1. **Arayüzden:** Grafana > Dashboards > New > Import > JSON dosyasını yükle.
2. **Kodla (önerilen):** ConfigMap olarak ver, Grafana sidecar'ı otomatik yükler:
   ```bash
   kubectl -n monitoring create configmap gorev-api-dashboard \
     --from-file=ders-12-gozlemlenebilirlik/grafana/gorev-api-dashboard.json
   kubectl -n monitoring label configmap gorev-api-dashboard grafana_dashboard=1
   ```
