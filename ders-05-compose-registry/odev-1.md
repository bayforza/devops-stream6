# Ödev 1: Güvenli Docker İmajı Oluşturma ve Registry'ye Gönderme

**Veriliş:** Ders 5 (1 Nisan) · **Teslim:** eğitmenin duyurduğu tarih · **Geri bildirim:** teslimden sonra 7 gün içinde

## Görev
Örnek uygulamayı (ya da kendi seçtiğin küçük bir uygulamayı) üretime uygun bir imaja dönüştür:

1. Multi-stage Dockerfile yaz.
2. İmajı Trivy ile tara ve **kritik** zafiyetleri gider.
3. İmajı Docker Hub, AWS ECR ya da Azure ACR'ye **git SHA ve SemVer** tag'leriyle gönder.

## Kabul kriterleri
- [ ] Multi-stage build kullanılmış
- [ ] Konteyner root olmayan kullanıcıyla çalışıyor (`docker run --rm <imaj> id` ile kanıtla)
- [ ] Trivy taramasında CRITICAL bulgu yok
- [ ] İmaj boyutu 250 MB'ın altında
- [ ] `.dockerignore` var; imajda `.git`, `.env` ya da test dosyası yok
- [ ] `HEALTHCHECK` ya da `/health` uç noktası var
- [ ] İmaj en az iki tag ile registry'de (ör. `3f2a9c1` ve `1.0.0`)

## Teslim
Kendi fork'unun linki ve repo içinde `odev-1/` klasörü:
- `Dockerfile` ve `.dockerignore`
- `trivy-rapor.json` (`trivy image --format json -o trivy-rapor.json <imaj>`)
- `README.md`: registry'deki imajın adresi, imaj boyutu, düzelttiğin zafiyetler ve nasıl düzelttiğin

## Puanlama (100)
| Ölçüt | Puan |
|---|---|
| Multi-stage ve küçük imaj | 25 |
| Güvenlik: non-root, gizli bilgi yok, kritik zafiyet yok | 30 |
| Registry ve tagging stratejisi | 20 |
| Build cache dostu katman sırası | 10 |
| README'nin açıklığı | 15 |

## Bonus (+10)
CI'da (GitHub Actions) imajı build edip Trivy taraması kritik bulguda pipeline'ı kıracak şekilde kurmak.
