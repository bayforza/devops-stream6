# Değer Akışı Haritası (Value Stream Map) Şablonu

**Değişiklik:** (ör. "ödeme ekranındaki bir metnin değişmesi")

| # | Adım | Kim yapıyor | İşlem süresi | Bekleme süresi | Not (onay, el ile iş, bağımlılık) |
|---|---|---|---|---|---|
| 1 | İş tanımı / ticket | | | | |
| 2 | Geliştirme | | | | |
| 3 | Code review / PR | | | | |
| 4 | Build ve test | | | | |
| 5 | Test ortamına deploy | | | | |
| 6 | QA / kabul testi | | | | |
| 7 | Değişiklik onayı (CAB vb.) | | | | |
| 8 | Production deploy | | | | |
| 9 | Doğrulama / izleme | | | | |

**Toplam işlem süresi (A):** ......  **Toplam bekleme süresi (B):** ......

**Akış verimliliği = A / (A + B) = ......%**

## Sorular
- En uzun bekleme hangi adımda? Neden?
- Hangi adım tamamen el ile yapılıyor ve otomatikleştirilebilir?
- Hangi adımda iş geri dönüyor (rework)?

## Örnek (eğitmen vakası)
| Adım | İşlem | Bekleme |
|---|---|---|
| Geliştirme | 4 saat | - |
| PR review | 20 dk | 2 gün |
| Manuel test ortamı kurulumu | 3 saat | 1 gün |
| Haftalık release penceresi | 1 saat | 4 gün |
| **Toplam** | **8 saat 20 dk** | **7 gün** |

Akış verimliliği yaklaşık %5: zamanın %95'i beklemekle geçiyor. Otomasyon ve GitOps sonrası aynı değişiklik
aynı gün production'a çıkıyor.
