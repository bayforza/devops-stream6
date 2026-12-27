# Ders 2: Terraform ile Altyapıyı Kodla Yönetmek

**Tarih:** 23 Mart · **Süre:** 1,5 saat

## Hedefler
- `init / plan / apply / destroy` iş akışını uygulamak
- Remote state ile ekip içinde güvenli çalışmak
- Yeniden kullanılabilir bir modül yazmak ve iki ortamda kullanmak
- Checkov ile IaC güvenlik taraması yapıp bulunan açığı düzeltmek

## Klasör yapısı
```
modules/vpc-ec2/     VPC + public subnet + security group + EC2 modülü
envs/dev/            modülün dev ortamı için kullanımı
envs/test/           aynı modül, farklı değişkenlerle (mini görev)
bootstrap-state/     remote state için S3 bucket (bir kez kurulur)
```

## Ön koşullar
- Terraform 1.10 veya üstü, AWS CLI v2
- `aws configure` ile ayarlanmış bir IAM kullanıcısı (root hesap **değil**)
- AWS hesabında bütçe alarmı (lab rehberinde)

## Uygulama adımları

### 1. Yerel state ile başla
```bash
cd ders-02-terraform/envs/dev
terraform init
terraform fmt -check && terraform validate
terraform plan -out plan.tfplan
terraform apply plan.tfplan
terraform output               # public IP ve SSH komutu
curl http://$(terraform output -raw public_ip)   # user_data ile kurulan nginx sayfası
```

### 2. Checkov ile tara ve açığı düzelt
```bash
checkov -d ../../modules/vpc-ec2 --compact
```
Checkov 10'dan fazla bulgu listeler. Bunlardan ikisi bilerek bırakılmış gerçek açıklar (kodda `DERS 2` yorumuyla
işaretli): SSH'ın tüm internete açık olması (`CKV_AWS_24`) ve EC2 diskinin şifrelenmemesi (`CKV_AWS_8`). İkisini düzelt,
taramayı tekrar çalıştır ve listeden çıktıklarını gör.

Kalan bulgular (public subnet, herkese açık HTTP, flow log, detaylı izleme vb.) bu lab için bilinçli tercihler.
Tartışın: hangisini production'da düzeltirdiniz, hangisini gerekçesiyle `#checkov:skip` ile geçerdiniz?

### 3. Remote state'e geç
```bash
cd ../../bootstrap-state && terraform init && terraform apply   # state bucket'ını kurar
cd ../envs/dev
cp backend.tf.example backend.tf     # bucket adını düzenle
terraform init -migrate-state
```

### 4. Temizlik
```bash
terraform destroy
```

## Mini görev
`envs/test` klasöründe aynı modülü farklı CIDR, instance tipi ve `environment = "test"` ile kur.
`terraform plan` çıktısını ve iki ortamın tag'lerini karşılaştır.

## Sık hatalar
- `Error: No valid credential sources found` → `aws configure` ya da `AWS_PROFILE` eksik.
- State dosyasını repoya göndermek → `.gitignore` bunu engeller, yine de `git status` ile kontrol et.
