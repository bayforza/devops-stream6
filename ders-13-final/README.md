# Ders 13: Final: Proje Sunumları, DevOps Kariyer Yol Haritası ve Soru-Cevap

**Tarih:** 29 Nisan · **Süre:** 1,5 saat

## Akış
1. 12 derste kurulan pipeline'ın tek slaytlık özeti (eğitmen, 5 dk)
2. Sunum formatı ve geri bildirim ölçütleri (5 dk)
3. Katılımcı sunumları: kişi ya da ekip başına 5 dk + 2 dk geri bildirim
4. Sertifika ve kariyer yol haritası (10 dk)
5. Soru-cevap ve kapanış

## Dosyalar
| Dosya | İçerik |
|---|---|
| [proje-sunum-sablonu.md](proje-sunum-sablonu.md) | 5 dakikalık sunumun iskeleti |
| [degerlendirme-olcutleri.md](degerlendirme-olcutleri.md) | Geri bildirim formu |
| [sertifika-yol-haritasi.md](sertifika-yol-haritasi.md) | Ek materyal |

## Kursun tamamı tek resimde
```
Terraform (AWS/Azure)          Ansible
   │ altyapı                      │ sunucu konfigürasyonu
   ▼                              ▼
kod ─► GitHub ─► Jenkins ─► Docker imajı ─► Registry ─► GitOps reposu ─► Argo CD ─► Kubernetes (Helm + Ingress/TLS)
        PR       test/Sonar/Trivy                                                         │
                                                                     Prometheus/Grafana ◄─┤ metrik
                                                                     Fluent Bit/ELK    ◄─┘ log
```
