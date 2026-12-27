# Ders 7 - Kubernetes Manifest Şablonları

Kendi uygulamana uyarlayabileceğin, üretime yakın varsayılanlarla yazılmış YAML dosyaları. Örnek imaj olduğu gibi
çalışır (`nginx-unprivileged`), yani önce cluster'ında deneyip sonra kendi imajınla değiştirebilirsin.

| Dosya | İçerik |
|---|---|
| `00-namespace.yaml` | Namespace ve Pod Security etiketleri |
| `10-config.yaml` | ConfigMap ve Secret |
| `20-pvc.yaml` | PersistentVolumeClaim |
| `30-deployment.yaml` | Deployment: probe, kaynak, güvenlik ayarları, volume'lar |
| `40-service.yaml` | ClusterIP Service |
| `50-hpa.yaml` | HorizontalPodAutoscaler |
| `60-pdb.yaml` | PodDisruptionBudget |
| `istege-bagli/ingress.yaml` | Ingress + TLS |
| `istege-bagli/gateway-api.yaml` | Aynı yönlendirmenin Gateway API karşılığı |

## Kullanım
```bash
# Önce dene
kubectl apply -f .
kubectl -n uygulama-dev get deploy,pod,svc,pvc,hpa
kubectl -n uygulama-dev port-forward svc/uygulama 8080:80     # http://localhost:8080

# Kendi adınla kopyala
mkdir ../benim && cp *.yaml ../benim/ && sed -i 's/uygulama/benim-api/g' ../benim/*.yaml   # macOS: sed -i ''
kubectl diff -f ../benim/     # uygulamadan önce farkı gör

# Temizlik
kubectl delete namespace uygulama-dev
```

## Uyarlarken değiştir
- [ ] `image`: kendi imajın ve sabit bir tag (`latest` değil)
- [ ] `containerPort` ve probe yolları (`/` yerine uygulamanın sağlık uç noktaları)
- [ ] `runAsUser`: imajındaki kullanıcının UID'si
- [ ] `resources`: `kubectl top pod` ile ölçüp ayarla
- [ ] `readOnlyRootFilesystem: true` ise yazılan her klasör için bir `emptyDir`
- [ ] PVC gerekmiyorsa `20-pvc.yaml` dosyasını sil

## Bilmen gerekenler
- **ReadWriteOnce ve birden fazla replika:** RWO disk tek bir **node**'a bağlanır; pod'lar farklı node'lara dağılınca
  bazıları açılamaz. Bu yüzden PVC, Deployment'ta yorum satırı olarak duruyor. Açarsan tek replika kullan. Veritabanı
  gibi durum tutan işler için StatefulSet daha uygun. (Bağlanmayan PVC'nin `Pending` görünmesi normal.)
- **HPA:** metrics-server gerekir. HPA varken Deployment'ta `replicas` yazma; her `apply` ölçeklemeyi sıfırlar.
- **CPU limiti yok:** Bilinçli tercih. CPU limiti gereksiz yavaşlatmaya (throttling) yol açabilir; bellek limiti ise şart.
- **Ingress mi Gateway API mi?** Ingress API çalışmaya devam ediyor ama yeni özellik almıyor. Topluluğun Ingress NGINX
  controller'ı Mart 2026'da emekliye ayrıldı ve güvenlik yaması almıyor. Yeni projede Gateway API ya da bakımı süren bir
  Ingress controller (Traefik, Contour vb.) seç.
- **Secret:** base64 şifreleme değildir. Gerçek değerleri repoya koyma.
