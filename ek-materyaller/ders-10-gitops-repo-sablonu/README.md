# Ders 10 - Argo CD Application Örneği ve GitOps Repo Yapısı Rehberi

Bu klasörü ayrı bir Git reposu olarak aç. Repo tek bir soruya cevap verir: **hangi ortamda, hangi sürüm, hangi ayarla
çalışıyor?** Argo CD bu repoyu izler ve cluster'ı buradaki duruma getirir.

## Neden ayrı repo?
| Uygulama reposu | GitOps reposu |
|---|---|
| Kaynak kod, Dockerfile, Helm chart | Ortam başına sürüm ve ayarlar |
| CI burada çalışır, imajı üretir | CD buradan beslenir |
| Commit = kod değişikliği | Commit = ortam değişikliği (deploy kaydı) |
| Geliştiriciler yazar | Pipeline (dev) ve onaylı PR'lar (prod) yazar |

Aynı repoda tutarsan pipeline'ın yazdığı her sürüm commit'i CI'ı yeniden tetikler ve deploy geçmişi kod geçmişine karışır.

## Yapı
```
kok-uygulama.yaml               "app of apps": elle uygulanan tek dosya
argocd/
  proje.yaml                    AppProject: hangi repo, hangi namespace'e yazabilir
  uygulama-dev.yaml             Application: otomatik senkron
  uygulama-prod.yaml            Application: elle senkron
ortamlar/
  dev/uygulama/values.yaml      dev sürümü ve ayarları
  prod/uygulama/values.yaml     prod sürümü ve ayarları
```
Ortamlar için ayrı **klasör** kullan, ayrı dal (branch) değil: iki ortamın farkını tek `diff` ile görürsün, dallar
arasında yanlış merge riski olmaz.

## Kurulum
1. `<kullanici>`, `<uygulama-reposu>`, `<gitops-reposu>` ve chart yolunu kendi değerlerinle değiştir, repoyu push et:
   ```bash
   grep -rn '<' --include='*.yaml' .      # doldurulmamış alan kaldı mı?
   ```
2. Argo CD kurulu cluster'da kök uygulamayı bir kez uygula:
   ```bash
   kubectl apply -f kok-uygulama.yaml
   kubectl -n argocd get applications
   ```
   Bundan sonra `argocd/` altına eklenen her Application kendiliğinden oluşur.
3. Repo özelse Argo CD'ye salt okunur erişim ver: Settings > Repositories (deploy key ya da GitHub App).

## Günlük akışlar
| İş | Nasıl |
|---|---|
| dev'e yeni sürüm | Pipeline `ortamlar/dev/uygulama/values.yaml` içindeki `image.tag` değerini commit eder |
| prod'a çıkış | Aynı tag'i `ortamlar/prod/...` dosyasına yazan PR, onay, merge, Argo CD'de Sync |
| Geri alma | `git revert <commit>`; `argocd app rollback` otomatik senkron açıkken çalışmaz |
| Acil elle değişiklik | dev'de `selfHeal` geri alır. Kalıcı olması için Git'e yaz |
| Ayar değişikliği | Values dosyasında PR; cluster'da `kubectl edit` yok |

```bash
# Sürüm yükseltme (dev → prod)
TAG=$(yq '.image.tag' ortamlar/dev/uygulama/values.yaml)
git switch -c "prod-$TAG"
TAG=$TAG yq -i '.image.tag = strenv(TAG)' ortamlar/prod/uygulama/values.yaml
git commit -am "prod: uygulama $TAG" && git push -u origin "prod-$TAG"   # sonra PR aç
```

## Kontrol listesi
- [ ] Tag değişmez (git SHA ya da SemVer); `latest` yok. Tag değişmezse Argo CD yeni imajı fark etmez.
- [ ] Repoda düz metin Secret yok (External Secrets, Sealed Secrets ya da SOPS)
- [ ] `main` dalı korumalı; prod klasörü için CODEOWNERS onayı zorunlu
- [ ] Pipeline'ın token'ı sadece bu repoya yazabiliyor
- [ ] `prune` açık olan ortamda silinen dosyanın kaynağı da sileceği ekipçe biliniyor
- [ ] OutOfSync ve Degraded durumları için bildirim var
