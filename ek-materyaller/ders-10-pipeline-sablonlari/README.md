# Ders 10 - Pipeline Şablonları: Jenkins, GitHub Actions, Azure DevOps

Aynı pipeline'ın üç araçtaki iskeleti. Aşamalar, sıralama, koşullar ve onay adımı hazır; build, test, tarama ve deploy
komutlarını kendi projene göre sen yazarsın (`TODO` satırları).

| Dosya | Nereye koyulur |
|---|---|
| `jenkins/Jenkinsfile` | Repo köküne `Jenkinsfile` olarak |
| `github-actions/pipeline.yml` | `.github/workflows/pipeline.yml` |
| `azure-devops/azure-pipelines.yml` | Repo köküne `azure-pipelines.yml` olarak |

## Akış
```
                 PR'da da çalışır                    │      sadece main
Kontrol (lint + test, paralel) ─► Build ─► Tarama ───┼─► Yayınla ─► Staging ─► [onay] ─► Production
```
- **Kontrol** başarısızsa imaj hiç oluşturulmaz.
- **Tarama** registry'ye göndermeden önce yapılır: açığı olan imaj dışarı çıkmaz.
- Staging ve production **aynı imajı** kullanır; production için yeniden build yapılmaz.

## Kavramların karşılıkları
| Kavram | Jenkins | GitHub Actions | Azure DevOps |
|---|---|---|---|
| Tanım dosyası | `Jenkinsfile` (Groovy) | `.github/workflows/*.yml` | `azure-pipelines.yml` |
| Çalıştığı yer | `agent` | `runs-on` (runner) | `pool` (agent) |
| Üst düzey bölüm | `stage` | `job` | `stage` → `job` |
| Komut | `sh` | `run` | `script` |
| Hazır adım | Eklenti adımları | `uses:` (action) | `task:` |
| Sıralama | Yazılış sırası | `needs` | `dependsOn` |
| Paralel çalışma | `parallel { }` | Birbirine bağlı olmayan job'lar | Birbirine bağlı olmayan job'lar |
| Koşul | `when { branch 'main' }` | `if:` | `condition:` |
| Gizli bilgi | Credentials + `withCredentials` | Secrets + `${{ secrets.X }}` | Variable group / Key Vault + `$(X)` |
| Elle onay | `input` | Environment > Required reviewers | Environment > Approvals and checks |
| Test raporu | `junit` | Artifact ya da bir action | `PublishTestResults@2` |
| Her durumda çalışan adım | `post { always { } }` | `if: always()` | `condition: always()` |
| Aynı anda tek deploy | `disableConcurrentBuilds()` | `concurrency` | Environment > Exclusive lock |

## Kullanırken
- [ ] `TODO` satırlarının hepsini doldur; `echo` ile bırakılan aşama hep yeşil görünür ve yanıltır.
- [ ] Registry şifresini araçtaki gizli bilgi deposuna koy, dosyaya yazma.
- [ ] GitHub Actions ve Azure DevOps'ta production ortamına onaylayan kişiyi arayüzden ekle; YAML tek başına onay istemez.
- [ ] Main dalına branch koruması ekle: "Kontrol" başarılı olmadan merge olmasın.
- [ ] Üçüncü taraf action'ları tam commit SHA'sına sabitle (`uses: sahip/action@<40 karakter SHA>`). Tag'ler sonradan
      değiştirilebilir: Mart 2026'da `trivy-action` tag'leri ele geçirilip zararlı koda yönlendirildi.
- [ ] Bir testi bilerek kırıp pipeline'ın gerçekten durduğunu gör.
