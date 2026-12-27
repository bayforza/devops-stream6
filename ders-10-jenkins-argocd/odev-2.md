# Ödev 2: Kubernetes'e Otomatik Deploy Eden CI/CD Pipeline'ı

**Veriliş:** Ders 10 (20 Nisan) · **Son teslim:** 29 Nisan · **Puan:** 100 · **Geri bildirim:** 7 gün içinde

## Görev
Gorev API için **Build → Test → Scan → Deploy** aşamalarından oluşan bir Jenkins pipeline'ı kur ve uygulamayı
Helm chart ile Kubernetes'e (kind yeterli) deploy et. Kendi uygulamanı da kullanabilirsin; kriterler aynıdır.

## Başlangıç
| Ne | Nerede |
|---|---|
| Uygulama, testler, Dockerfile | [app/](../app) (Ödev 1'deki imajını da kullanabilirsin) |
| Helm chart | [ders-08-helm-ingress/charts/gorev-api](../ders-08-helm-ingress/charts/gorev-api) |
| İskelet Jenkinsfile (6 TODO) | [odev-2-baslangic/Jenkinsfile](odev-2-baslangic/Jenkinsfile) |
| Jenkins'e deploy yetkisi (RBAC) | [odev-2-baslangic/jenkins-deployer.yaml](odev-2-baslangic/jenkins-deployer.yaml) |
| Ortam değerleri | [odev-2-baslangic/values-odev2.yaml](odev-2-baslangic/values-odev2.yaml) |

Ön koşul: `make cluster` ile kurulan kind cluster ve [Ders 10 README](README.md)'sindeki Jenkins kurulumu.
Ingress, SonarQube ve Argo CD bu ödev için gerekmez.

```bash
mkdir odev-2 && cp ders-10-jenkins-argocd/odev-2-baslangic/* odev-2/
kubectl apply -f odev-2/jenkins-deployer.yaml
```

Jenkins'te:
1. **Manage Jenkins > Plugins:** `junit` eklentisi kurulu olmalı.
2. **Manage Jenkins > Credentials:** `dockerhub` kimliğiyle Username/Password kaydı (parola yerine access token).
3. **New Item > Multibranch Pipeline:** kaynak olarak fork'un, Script Path `odev-2/Jenkinsfile`.

## Adımlar
1. İskeletteki 6 TODO'yu tamamla. Ders 10'un Jenkinsfile'ı GitOps ile deploy eder; bu ödevde Deploy stage'i
   doğrudan `helm upgrade --install` çalıştırır.
2. Pipeline'ı çalıştır ve uygulamaya eriş:
   ```bash
   kubectl -n gorev-odev2 port-forward svc/gorev-api 8000:80
   curl localhost:8000/        # "version" alanı commit SHA'sını göstermeli
   ```
3. `app/src/gorev_api/main.py` içinde `/` cevabına bir alan ekle, push et, ikinci sürümün otomatik çıktığını gör.
4. Bir testi bilerek kır, push et. Pipeline Test'te durmalı ve çalışan sürüm değişmemeli. Sonra testi düzelt.

## Kabul kriterleri
- [ ] Declarative Jenkinsfile repoda; agent Kubernetes pod'u olarak çalışıyor
- [ ] Build, Test, Scan ve Deploy stage'leri var; biri kırılınca sonrakiler çalışmıyor
- [ ] Test sonuçları Jenkins'te görünüyor (`junit`), test kırıldığında da
- [ ] Trivy taraması düzeltmesi olan CRITICAL bulguda pipeline'ı durduruyor
- [ ] İmaj, taramadan geçtikten sonra git SHA tag'iyle registry'ye gönderiliyor
- [ ] `helm history gorev-api -n gorev-odev2` en az iki sürüm gösteriyor
- [ ] Kırık testte deploy olmadığı kanıtlanmış
- [ ] Credential'lar Jenkins Credentials'ta; Jenkinsfile'da ve loglarda düz metin şifre yok
- [ ] Jenkins'in yetkisi tek namespace ile sınırlı (`cluster-admin` verilmemiş)

## Teslim
Fork'unda `odev-2/` klasörü:
- `Jenkinsfile`, `values-odev2.yaml` ve değiştirdiysen Helm chart
- `kanit/`: başarılı ve kırık pipeline çalışmasının ekran görüntüleri, `helm history` ve `kubectl get pods` çıktısı
- `README.md`: mimari çizim (basit kutu-ok yeterli), kurulum adımları, karşılaştığın bir sorun ve çözümü

LMS'e, fork'unun linkini içeren kısa bir PDF ya da metin dosyası yükle.

## Puanlama (100)
| Ölçüt | Puan |
|---|---|
| Pipeline yapısı ve stage'lerin doğruluğu | 30 |
| Güvenlik: tarama kapısı, credential ve yetki yönetimi | 20 |
| Helm ile deploy ve sürüm geçmişi | 20 |
| Hata durumunun yönetimi (kırık test, başarısız deploy) | 15 |
| Dokümantasyon | 15 |

## Bonus (+15)
Deploy'u doğrudan `helm upgrade` yerine **Argo CD** ile yap: pipeline GitOps reposundaki tag'i güncellesin,
Argo CD senkronize etsin.

## Sık karşılaşılan sorunlar
- **`Cannot connect to the Docker daemon`:** dind konteyneri birkaç saniye geç açılır. Build'den önce
  `docker info` başarılı olana kadar bekle.
- **`forbidden: User "system:serviceaccount:jenkins:default"`:** pod'da `serviceAccountName: jenkins-deployer`
  yok ya da `jenkins-deployer.yaml` uygulanmamış.
- **`ImagePullBackOff`:** Docker Hub reposu private ya da `image.repository` yanlış.
- **`another operation (install/upgrade/rollback) is in progress`:** yarıda kalan bir Helm işlemi var.
  `helm history` ile bak, `helm rollback` ile son sağlam sürüme dön.
- **Pod `Pending` kalıyor:** Docker'a en az 6 GB bellek ver.
