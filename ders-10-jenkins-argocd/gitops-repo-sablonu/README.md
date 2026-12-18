# GitOps Reposu Şablonu

Bu klasör ayrı bir repo olarak açılır (ör. `devops-stream6-gitops`). Uygulama kodu ile ortam durumu
ayrı repolarda tutulur:

| Uygulama reposu (devops-stream6) | GitOps reposu (devops-stream6-gitops) |
|---|---|
| Kaynak kod, Dockerfile, Helm chart | Her ortamda **hangi sürümün** hangi ayarla çalıştığı |
| CI burada çalışır | CD (Argo CD) burayı izler |
| Geliştiriciler sık commit atar | Değişiklikler küçük, izlenebilir, PR ile |

## Yapı
```
envs/
  dev/gorev-api-values.yaml     Jenkins her main build'inde image.tag'i günceller (otomatik sync)
  prod/gorev-api-values.yaml    PR + onay ile güncellenir (elle sync)
```

## Prensipler
1. **Declarative:** istenen durum YAML olarak Git'te.
2. **Versiyonlu ve değiştirilemez:** her değişiklik bir commit; geri almak `git revert`.
3. **Pull tabanlı:** cluster'a dışarıdan `kubectl apply` yok; Argo CD cluster içinden Git'i çeker.
4. **Sürekli uzlaştırma:** cluster'daki elle değişiklikler (drift) otomatik düzeltilir.

## Promosyon (dev → prod)
```bash
TAG=$(yq '.image.tag' envs/dev/gorev-api-values.yaml)
git switch -c promote-$TAG
yq -i ".image.tag = \"$TAG\"" envs/prod/gorev-api-values.yaml
git commit -am "prod: gorev-api $TAG" && git push -u origin promote-$TAG
# PR aç, onay sonrası merge, Argo CD'de gorev-api-prod > Sync
```
