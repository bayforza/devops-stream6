# Ders 3: AWS ve Azure'da Bulut Altyapısı Kurmak ve Yönetmek

**Tarih:** 25 Mart · **Süre:** 1,5 saat

## Hedefler
- Proje için servis modelini (IaaS, PaaS, SaaS) ve sağlayıcıyı gerekçeli seçmek
- AWS ve Azure'da ağ, kimlik ve sunucu kaynaklarını güvenli kurmak
- Maliyeti tag, bütçe alarmı ve doğru boyutlandırma ile kontrol etmek

## Dosyalar
| Dosya | Ne için |
|---|---|
| [aws-azure-eslestirme.md](aws-azure-eslestirme.md) | Servis eşleme tablosu ve karar soruları |
| [azure-vm/](azure-vm) | Ders 2'deki sunucunun Azure karşılığı (Terraform) |
| [maliyet-kontrolu/](maliyet-kontrolu) | AWS bütçe alarmı (mini görev) |

## Canlı demo
1. Ders 2'deki AWS sunucusunu `envs/dev` ile kur (ya da hâlâ açıksa kullan).
2. Aynı sunucuyu Azure'da kur:
   ```bash
   az login
   cd ders-03-bulut-aws-azure/azure-vm
   cp terraform.tfvars.example terraform.tfvars   # IP'ni yaz
   terraform init && terraform apply
   ssh azureuser@$(terraform output -raw public_ip)
   ```
3. İki kodu yan yana aç: `aws_vpc` ↔ `azurerm_virtual_network`, `aws_security_group` ↔ `azurerm_network_security_group`,
   `aws_instance` ↔ `azurerm_linux_virtual_machine`. Neler aynı, neler farklı?
4. Temizlik: her iki tarafta `terraform destroy`.

## Tartışma: Türkiye bağlamı
- AWS'nin Türkiye'de tam bir bölgesi yok; en yakın bölgeler Frankfurt (eu-central-1), Milano, Bahreyn. Mayıs 2026'da
  İstanbul'da bir **Local Zone** açıldı (`eu-central-1-ist-1a`, Frankfurt'a bağlı): sınırlı sayıda servis, düşük gecikme.
- Azure'da da Türkiye bölgesi yok; West Europe, Germany West Central, Italy North sık seçilir.
- KVKK ve sektör düzenlemeleri (BDDK gibi) verinin nerede tutulacağını etkiler: bölgeyi seçmeden önce
  hangi verinin yurt dışına çıkabileceğini netleştir.

> Eğitmen notu: Bölge listeleri değişebiliyor; dersten önce iki sağlayıcının güncel bölge sayfalarını kontrol et.

## Mini görev
`maliyet-kontrolu/` ile Free Tier hesabında aylık 5 USD bütçe alarmı kur; tüm kaynaklarında
`Project`, `Environment`, `Owner` tag'lerinin olduğunu kontrol et.
