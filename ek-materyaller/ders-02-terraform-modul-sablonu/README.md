# Ders 2 - Terraform Modül Şablonu (AWS VPC + EC2, remote backend)

Kendi projene kopyalayıp uyarlayabileceğin bir başlangıç noktası. Derste yazdığımız modülün genelleştirilmiş hali:
birden fazla subnet ve sunucu alır, güvenli varsayılanlarla gelir.

```
modules/vpc-ec2/    VPC, public subnet'ler, security group, EC2 (yeniden kullanılabilir modül)
remote-backend/     state dosyası için S3 bucket (proje başına bir kez kurulur)
ornek/              modülün bir ortamda kullanımı + backend ayarı
```

## Kullanım
```bash
# 1. State bucket'ını kur (bir kez)
cd remote-backend
terraform init && terraform apply -var='bucket_prefix=benim-projem'
terraform output -raw bucket

# 2. Ortamı hazırla
cd ../ornek
cp backend.tf.example backend.tf              # bucket adını yaz
cp terraform.tfvars.example terraform.tfvars  # kendi IP'ni ve proje adını yaz
terraform init
terraform plan -out plan.tfplan
terraform apply plan.tfplan

# 3. İşin bitince: açık kalan her kaynak ücret çıkarabilir
terraform destroy
```

## Modül girdileri
| Değişken | Zorunlu | Varsayılan | Açıklama |
|---|---|---|---|
| `name` | evet | | Kaynak adlarının ön eki |
| `environment` | evet | | `dev`, `test`, `staging` ya da `prod` |
| `vpc_cidr` | hayır | `10.10.0.0/16` | VPC adres aralığı |
| `public_subnet_cidrs` | hayır | `["10.10.1.0/24"]` | Her eleman ayrı bir availability zone'da subnet olur |
| `instance_count` | hayır | `1` | EC2 sayısı; subnet'lere sırayla dağıtılır |
| `instance_type` | hayır | `t3.micro` | EC2 tipi |
| `allowed_ssh_cidrs` | hayır | `[]` | SSH izinli adresler. Boşsa 22 portu hiç açılmaz; `0.0.0.0/0` reddedilir |
| `ssh_public_key` | hayır | `null` | Verilirse EC2'ye eklenir |
| `user_data` | hayır | `null` | İlk açılışta çalışacak script |
| `tags` | hayır | `{}` | Tüm kaynaklara eklenecek ek tag'ler |

Çıktılar: `vpc_id`, `subnet_ids`, `security_group_id`, `public_ips`.

## Notlar
- **State kilidi:** Şablon S3'ün kendi kilidini (`use_lockfile = true`, Terraform 1.10+) kullanır. DynamoDB ile
  kilitleme artık kullanımdan kaldırılıyor; eski projelerde `dynamodb_table` satırını görürsen nedeni bu.
- **Güvenlik taraması:** `checkov -d modules/vpc-ec2 --compact`. Public subnet, herkese açık HTTP ve detaylı izleme
  gibi bulgular bu örnek için bilinçli tercihler. Kendi projende her birini ya düzelt ya da gerekçesini
  `#checkov:skip=<ID>:gerekçe` yorumuyla koda yaz.
- **Sürüm kontrolü:** `.terraform.lock.hcl` dosyasını kendi projende commit et; `*.tfstate` ve `*.tfvars` dosyalarını
  `.gitignore`'a ekle.
- **Üretimde eksik olanlar:** private subnet + NAT, load balancer, auto scaling ve VPC flow log. Bunları ayrı
  modüller olarak eklemek, tek modülü büyütmekten daha kolay yönetilir.
