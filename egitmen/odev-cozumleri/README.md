# Eğitmen çözümleri: Ödev 1 ve Ödev 2

Eğitmen için örnek çözümler ve değerlendirme notları. Katılımcıysan önce ödevi kendin yap:
[Ödev 1](../../ders-05-compose-registry/odev-1.md), [Ödev 2](../../ders-10-jenkins-argocd/odev-2.md).

## Ödev 1 (`odev-1/`)
Dosyaları katılımcının `odev-1/` klasörüne kopyalayıp build et. 27 Aralık 2026'da Trivy 0.77.0 ile ölçülen değerler:

| İmaj | Boyut (`docker images`) | Düzeltmesi olan CRITICAL |
|---|---|---|
| Başlangıç | 1,61 GB | 220 (219 işletim sistemi, 1 Python) |
| Yalnızca taban imaj değişmiş | 306 MB | 1 (h11 0.14.0, CVE-2025-43859) |
| Çözüm | 262 MB | 0 |

Zafiyet veritabanı her gün değişir. Kurstan hemen önce taramayı yinele.

Değerlendirirken bak:
- `h11` yükseltilmiş mi? Yalnızca taban imajı değiştirenler burada takılır.
- README'deki sayılar `trivy-once.json` ve `trivy-sonra.json` ile tutuyor mu?
- `COPY requirements.txt`, kaynak koddan önce mi?

## Ödev 2 (`odev-2/`)
RBAC ve values dosyaları [başlangıç klasöründekilerle](../../ders-10-jenkins-argocd/odev-2-baslangic) aynıdır; burada
yalnızca `Jenkinsfile` var. Bu dosya katılımcının fork'unda `odev-2/Jenkinsfile` olur; `<dockerhub-kullanici>` alanını doldur.

Denenenler: Groovy sözdizimi, JUnit raporu, dind bekleme adımı (yaklaşık 16 sn sürdü), Trivy kapısı, RBAC ve
`helm upgrade --install` (gerçek Kubernetes 1.34 API sunucusunda, `--atomic` olmadan).
**Denenmeyen:** pipeline'ın gerçek bir Jenkins'te baştan sona çalışması ve pod'ların ayağa kalkması. Dersten önce bir kez çalıştır.

Değerlendirirken bak:
- `post { always { junit ... } }` var mı? Yoksa kırık testte rapor görünmez.
- Push, Scan'den sonra mı?
- `--atomic` ya da `--wait` var mı? Yoksa bozuk sürüm "başarılı" görünür.
- Jenkins'e `cluster-admin` verilmiş mi? Verildiyse güvenlik puanından düş.
