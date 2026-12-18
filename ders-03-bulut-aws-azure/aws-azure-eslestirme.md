# AWS ve Azure Eşleme Tablosu

| Alan | AWS | Azure |
|---|---|---|
| Hesap / izolasyon | Account, Organizations | Subscription, Management Group |
| Kaynak gruplama | Tag, (CloudFormation stack) | Resource Group + tag |
| Sanal ağ | VPC | Virtual Network (VNet) |
| Alt ağ | Subnet (AZ'ye bağlı) | Subnet (bölge geneli) |
| Güvenlik duvarı (instance) | Security Group | Network Security Group (NSG) |
| Sanal makine | EC2 | Virtual Machine |
| Nesne depolama | S3 | Blob Storage |
| Blok disk | EBS | Managed Disk |
| Yönetilen veritabanı | RDS | Azure Database for PostgreSQL |
| Kimlik | IAM (user, role, policy) | Microsoft Entra ID + Azure RBAC |
| Konteyner registry | ECR | ACR |
| Yönetilen Kubernetes | EKS | AKS |
| Gizli bilgi | Secrets Manager / SSM Parameter Store | Key Vault |
| İzleme | CloudWatch | Azure Monitor |
| Maliyet | Budgets, Cost Explorer | Cost Management + Budgets |

## Servis modeli seçimi: aynı uygulama için üç mimari
| Model | Gorev API nasıl çalışır | Sen ne yönetirsin |
|---|---|---|
| IaaS | EC2 / Azure VM üzerinde Docker | İşletim sistemi, yamalar, ölçekleme |
| PaaS | App Runner / Azure Container Apps, RDS / Azure PostgreSQL | Uygulama ve konfigürasyon |
| SaaS | Hazır bir görev yönetimi ürünü | Sadece kullanıcılar ve veri |

## Karar soruları
1. Ekipte hangi sağlayıcıda deneyim var?
2. Verinin hangi ülkede tutulması gerekiyor?
3. Mevcut kimlik altyapısı ne (Active Directory / Entra ID)?
4. Aylık bütçe ve beklenen trafik ne?

## Yaygın güvenlik hataları
- Herkese açık S3 bucket / Blob container
- Root hesap ya da Global Admin ile günlük çalışma
- 0.0.0.0/0'a açık SSH / RDP
- Access key'lerin kod içinde ya da repoda kalması
- MFA'sız yönetici hesapları
