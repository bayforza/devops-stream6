# Ders 11 - Ansible Role Şablonu ve Örnek Inventory

`roles/ornek_rol` bir paketi kurar, konfigürasyonunu şablondan yazar ve servisini çalıştırır. Sunucu rollerinin büyük
kısmı bu üç adımdan oluşur; adını ve değişkenlerini değiştirerek kendi rolüne dönüştür. Örnek olarak `chrony`
(saat eşitleme) kurulu gelir.

```
ansible.cfg
site.yml                          hangi grup hangi rolü alır
inventory/
  hosts.yml                       statik inventory (YAML)
  aws_ec2.yml.example             dinamik inventory (AWS tag'lerine göre)
  group_vars/all.yml              tüm sunucular
  group_vars/web/vars.yml         web grubu
  group_vars/web/vault.yml.example   gizli değerler (şifrelenerek kullanılır)
roles/ornek_rol/
  defaults/main.yml               kullanıcının değiştirebileceği varsayılanlar (en düşük öncelik)
  vars/Debian.yml, RedHat.yml     işletim sistemine göre değişen adlar
  tasks/main.yml                  adımlar
  handlers/main.yml               sadece değişiklik olunca çalışan işler
  templates/                      Jinja2 şablonları
  meta/main.yml                   rol bilgisi
  meta/argument_specs.yml         girdi doğrulama
```

## Kullanım
```bash
ansible-inventory --graph                       # gruplar doğru mu?
ansible all -m ping                             # bağlantı var mı?

cp inventory/group_vars/web/vault.yml.example inventory/group_vars/web/vault.yml
ansible-vault encrypt inventory/group_vars/web/vault.yml

ansible-playbook site.yml --check --diff --ask-vault-pass   # ne değişecek?
ansible-playbook site.yml --ask-vault-pass                  # uygula
ansible-playbook site.yml --ask-vault-pass                  # tekrar: changed=0 olmalı
```

## Rolünü yazarken
- [ ] Rol değişkenlerinin hepsi rol adıyla başlıyor (`ornek_rol_...`): başka rollerle çakışmaz
- [ ] `command`/`shell` yerine modül kullanılıyor; mecbursan `creates` ya da `changed_when` var
- [ ] Modül adları tam yazılmış (`ansible.builtin.template`)
- [ ] Konfigürasyon değişince servis handler ile yenileniyor, her çalıştırmada değil
- [ ] Şifre içeren task'larda `no_log: true`
- [ ] `ansible-lint` temiz
- [ ] İkinci çalıştırma `changed=0`

## Değişken önceliği (düşükten yükseğe, sık kullanılanlar)
`defaults/` → `group_vars/all` → `group_vars/<grup>` → `host_vars/<sunucu>` → `vars/` → `-e` ile verilen
