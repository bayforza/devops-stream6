# Ders 8 - Helm Chart İskeleti ve Ortam Bazlı Values Dosyaları

Tek servisli bir uygulama için başlangıç chart'ı. Bağımlılık (veritabanı, önbellek) içermez; onları ihtiyacına göre
sen eklersin. Varsayılan imaj olduğu gibi çalışır, böylece önce dener, sonra kendi imajını yazarsın.

```
uygulama/                 chart
  Chart.yaml              chart ve uygulama sürümü
  values.yaml             tüm ayarlar ve varsayılanları
  values.schema.json      values doğrulaması: yanlış tip ya da eksik alan kurulumdan önce hata verir
  templates/              deployment, service, configmap, ingress, hpa, test
ortamlar/
  dev.yaml                sadece varsayılandan FARKLI olan değerler
  staging.yaml
  prod.yaml
```

## Kullanım
```bash
# Doğrula
helm lint uygulama -f ortamlar/dev.yaml
helm template uygulama uygulama -f ortamlar/prod.yaml | less

# Kur ya da güncelle (aynı komut)
helm upgrade --install uygulama uygulama -n uygulama-dev --create-namespace -f ortamlar/dev.yaml --wait

# Test et, geçmişe bak, geri al
helm test uygulama -n uygulama-dev
helm history uygulama -n uygulama-dev
helm rollback uygulama 1 -n uygulama-dev
```

## Kendi chart'ına dönüştür
1. `uygulama/` klasörünün ve `Chart.yaml` içindeki `name` alanının adını değiştir.
2. `values.yaml`: `image`, `containerPort`, `probes` ve `podSecurityContext.runAsUser` değerlerini güncelle.
3. Ortam değişkenlerini `config` altına yaz (ConfigMap olur). Gizli değerleri values dosyasına yazma; cluster'da bir
   Secret oluştur ve adını `existingSecret` ile ver.
4. Yeni bir kaynak gerekiyorsa `templates/` altına dosya ekle ve `enabled` anahtarıyla aç/kapat.

## Ortam dosyaları için kurallar
- Ortam dosyasına sadece farkları yaz; kopyalanmış satırlar zamanla birbirinden ayrışır.
- İmaj tag'ini dosyada sabit tutma; pipeline `--set image.tag=<sürüm>` ile versin ya da GitOps reposu yönetsin.
- `replicaCount` ve `autoscaling` birlikte kullanılmaz: HPA açıksa replika sayısını o belirler.
- Chart'ta değişiklik yaptıysan `version`, uygulama değiştiyse `appVersion` artar.

> **Helm sürümü:** Komutlar Helm 3 ve 4 ile çalışır. Başarısız kurulumda otomatik geri dönüş için Helm 4'te
> `--rollback-on-failure`, Helm 3'te `--atomic` kullanılır.
