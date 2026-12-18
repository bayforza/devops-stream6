# Ders 11: Ansible ile Konfigürasyon Otomasyonu

**Tarih:** 22 Nisan · **Süre:** 1,5 saat

## Hedefler
- Agentless mimariyi ve inventory'yi anlamak
- Rol tabanlı, idempotent playbook yazmak
- Hassas verileri Ansible Vault ile yönetmek

## Lab ortamı
Seçeneklerden biri yeterli:
1. **Vagrant** (önerilen): `vagrant up` ile 2 Ubuntu VM (`Vagrantfile`). VirtualBox gerekir.
2. **Bulut VM'leri:** Ders 2'deki modülle 2 EC2 aç (`instance_count` ekleyerek ya da modülü iki kez çağırarak),
   `inventory/hosts.ini` içinde IP ve kullanıcıyı değiştir (`ubuntu`/`ec2-user` ve `apt` yerine `dnf`'e dikkat:
   rol Ubuntu için yazıldı).
3. **Dinamik inventory:** `inventory/aws_ec2.yml` (tag'e göre EC2'leri bulur).

## Uygulama
```bash
cd ders-11-ansible
ansible-galaxy collection install -r requirements.yml
vagrant up
ansible web -m ping                               # bağlantı testi
ansible web -m setup -a 'filter=ansible_distribution*'   # facts

cp group_vars/web/vault.yml.example group_vars/web/vault.yml
ansible-vault encrypt group_vars/web/vault.yml

ansible-playbook site.yml --check --diff --ask-vault-pass   # kuru çalıştırma
ansible-playbook site.yml --ask-vault-pass                  # changed > 0
ansible-playbook site.yml --ask-vault-pass                  # changed = 0 → idempotent

curl http://192.168.56.11/
curl -u admin:<vault-şifresi> http://192.168.56.12/yonetim/
```

## Dosyalar
```
ansible.cfg                 varsayılan inventory ve ayarlar
inventory/hosts.ini         statik inventory
inventory/aws_ec2.yml       dinamik inventory örneği
site.yml                    ana playbook
group_vars/web/             grup değişkenleri + vault
roles/nginx/                tasks, handlers, templates, defaults, meta
Vagrantfile                 lab VM'leri
```

## Terraform ile farkı (tartışma)
| | Terraform | Ansible |
|---|---|---|
| Asıl işi | Altyapıyı **oluşturmak** (VM, ağ, DB) | Var olan sunucuyu **yapılandırmak** |
| Yaklaşım | Declarative, state dosyası | Prosedürel görünümlü ama modüller idempotent, state yok |
| Birlikte | Terraform VM'i açar, çıktıdaki IP ile Ansible yapılandırır | |

## Mini görev
`roles/` altında kendi rolünü yaz (ör. `ufw` ile güvenlik duvarı ya da `node_exporter` kurulumu),
Vault'lu bir değişken ekle ve ikinci çalıştırmada `changed=0` olduğunu göster.
