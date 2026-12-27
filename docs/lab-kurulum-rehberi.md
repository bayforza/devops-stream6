# Lab Ortamı Kurulum Rehberi

Robot Dreams DevOps ve CI/CD Eğitimi (Stream 6) · **Ders 1'den önce** tamamla. Yaklaşık 1-2 saat sürer.

Bu kursta her şeyi kendi bilgisayarında çalıştıracaksın: Docker, yerel bir Kubernetes cluster'ı (kind), Helm,
Terraform ve Ansible. Bulut hesapları (AWS, Azure) Ders 2, 3 ve 8'de kısa süreli kullanılır.

## 1. Donanım ve işletim sistemi

| | En az | Önerilen |
|---|---|---|
| RAM | 8 GB | 16 GB (Ders 10 ve 12'de Jenkins, SonarQube, Prometheus ve Elasticsearch aynı anda çalışır) |
| Boş disk | 30 GB | 50 GB |
| İşlemci | 4 çekirdek | 8 çekirdek |
| İşletim sistemi | macOS 13+, Windows 10/11 (WSL2 ile), Ubuntu 22.04/24.04 | |

Windows'ta tüm komutlar **WSL2 içindeki Ubuntu terminalinde** çalıştırılır. Apple Silicon (M1-M4) Mac'lerde her şey
çalışır; sadece Ders 11'deki Vagrant VM'leri için ayrıca not var.

## 2. Hesaplar

| Hesap | Ne için | Not |
|---|---|---|
| GitHub | Kurs reposunu fork'lamak, ödevler, CI | Ücretsiz |
| Docker Hub | İmajları göndermek (Ders 5, 10) | Ücretsiz; bir access token oluştur |
| AWS | Ders 2-3 (VPC, EC2), isteğe bağlı EKS | Kart bilgisi istenir; yeni hesaplarda **Free plan** seç, bütçe alarmı kur (bölüm 6) |
| Azure | Ders 3 (VM), Ders 8 (AKS demosu) | Ücretsiz hesap kredisiyle; aynı şekilde bütçe alarmı kur |

> Bulut hesaplarında **root / Global Admin hesabıyla çalışma.** AWS'de IAM kullanıcısı ya da IAM Identity Center
> kullanıcısı aç, MFA'yı aç.

## 3. Araçlar

| Araç | Ders | Kontrol komutu |
|---|---|---|
| Git | Hepsi | `git --version` |
| Docker (Desktop / Engine) | 4-12 | `docker run --rm hello-world` |
| kubectl | 6-12 | `kubectl version --client` |
| kind | 6-12 | `kind version` |
| Helm | 8-12 | `helm version` |
| Terraform 1.10+ | 2-3 | `terraform version` |
| AWS CLI v2 | 2-3 | `aws --version` |
| Azure CLI | 3, 8 | `az version` |
| Python 3.11+ ve pip | Örnek uygulama, Ansible | `python3 --version` |
| make | Yardımcı komutlar | `make --version` |
| Trivy | 5, 10 | `trivy --version` |
| Ansible | 11 | `ansible --version` |
| Vagrant + VirtualBox (isteğe bağlı) | 11 | `vagrant --version` |
| Checkov (isteğe bağlı) | 2 | `checkov --version` |
| Kod editörü | Hepsi | VS Code + YAML, Docker, Kubernetes, HashiCorp Terraform eklentileri önerilir |

### 3a. macOS (Homebrew ile)
```bash
# Homebrew yoksa: https://brew.sh adresindeki tek satırlık komut
brew install git make python kubectl kind helm awscli azure-cli trivy ansible
brew tap hashicorp/tap && brew install hashicorp/tap/terraform
brew install --cask docker          # Docker Desktop; ilk açılışta izinleri ver
pipx install checkov 2>/dev/null || pip3 install --user checkov
```
Docker Desktop > Settings > Resources: **en az 6 GB bellek** (16 GB RAM'in varsa 8 GB), 4 CPU.

### 3b. Windows (WSL2 + Ubuntu)
1. PowerShell'i **yönetici olarak** aç: `wsl --install -d Ubuntu-24.04`, bilgisayarı yeniden başlat, Ubuntu kullanıcı
   adı ve şifresi oluştur.
2. Docker Desktop for Windows'u kur. Settings > General: "Use the WSL 2 based engine" açık;
   Settings > Resources > WSL Integration: Ubuntu-24.04 açık.
3. Kalan her şeyi **Ubuntu terminalinde** bölüm 3c'deki gibi kur (Docker Engine adımını atla, Desktop yeterli).
4. Repoyu Windows dosya sisteminde (`/mnt/c/...`) değil, WSL içinde (`~/`) tut; çok daha hızlıdır.

### 3c. Ubuntu 22.04 / 24.04
```bash
sudo apt-get update
sudo apt-get install -y git make curl unzip ca-certificates gnupg python3 python3-pip python3-venv pipx

# Docker Engine (Docker'ın resmi apt deposu)
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
sudo apt-get update && sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker $USER      # sonra oturumu kapatıp aç

# kubectl (Kubernetes'in resmi deposu; v1.xx yerine güncel kararlı sürümü yaz)
K8S=v1.37
curl -fsSL https://pkgs.k8s.io/core:/stable:/$K8S/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes.gpg] https://pkgs.k8s.io/core:/stable:/$K8S/deb/ /" \
  | sudo tee /etc/apt/sources.list.d/kubernetes.list >/dev/null
sudo apt-get update && sudo apt-get install -y kubectl

# kind (sürümü https://github.com/kubernetes-sigs/kind/releases sayfasından kontrol et)
KIND=v0.33.0
ARCH=$(dpkg --print-architecture)
curl -Lo ./kind https://kind.sigs.k8s.io/dl/$KIND/kind-linux-$ARCH && chmod +x kind && sudo mv kind /usr/local/bin/

# Helm
curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 | bash

# Terraform (HashiCorp apt deposu)
curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/hashicorp.gpg
echo "deb [signed-by=/etc/apt/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(. /etc/os-release && echo $VERSION_CODENAME) main" \
  | sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
sudo apt-get update && sudo apt-get install -y terraform

# AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m).zip" -o awscliv2.zip && unzip -q awscliv2.zip && sudo ./aws/install && rm -rf aws awscliv2.zip

# Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Trivy, Ansible, Checkov
curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sudo sh -s -- -b /usr/local/bin
pipx install --include-deps ansible
pipx install checkov
pipx ensurepath
```

> Sürüm numaraları (`K8S`, `KIND`) Aralık 2026 itibarıyla günceldir. kubectl, cluster'dan en fazla bir küçük sürüm
> farklı olabilir; ikisini birlikte yükselt.

> Docker Desktop büyük şirketlerde (250+ çalışan ya da belirli ciro üstü) ücretli abonelik ister. Şirket
> bilgisayarı kullanıyorsan Rancher Desktop ya da Colima (macOS) iyi alternatiflerdir; kind ikisiyle de çalışır.

## 4. SSH anahtarı ve Git

```bash
ssh-keygen -t ed25519 -C "robot-dreams-lab"      # Enter'a basarak varsayılan yolu kabul et
cat ~/.ssh/id_ed25519.pub                         # GitHub > Settings > SSH and GPG keys'e ekle
git config --global user.name "Ad Soyad"
git config --global user.email "github-e-postan"
ssh -T git@github.com                             # "Hi <kullanıcı>!" görmelisin
```
Terraform örnekleri EC2 ve Azure VM'e bu anahtarı (`~/.ssh/id_ed25519.pub`) ekler.

## 5. Kurs reposu

```bash
# Eğitmenin paylaştığı repoyu GitHub'da Fork'la, sonra kendi fork'unu klonla
git clone git@github.com:<kullanici-adin>/devops-stream6.git
cd devops-stream6
make kontrol          # araçların listesi: zorunlu olanlar yeşil olmalı
```

## 6. Bulut hesapları: güvenli başlangıç

### AWS
> **Yeni hesaplarda ücretsiz kullanım değişti.** Hesap açarken "Free plan" seçersen en fazla 200 USD kredi alırsın
> (100 USD kayıtta, kalanı tanıtım adımlarını tamamlayınca). Plan 6 ay sonra ya da kredi bitince kapanır ve bu sırada
> karttan ücret alınmaz. Süre hesabı açtığın gün başlar; **hesabı Ders 2'den kısa süre önce aç.**

1. Root hesapla giriş yap, **MFA** aç.
2. IAM Identity Center ya da IAM'de kendine bir kullanıcı aç (lab için `AdministratorAccess` yeterli; root'u bir
   daha kullanma).
3. Billing > Budgets: aylık **5 USD** bütçe ve %80 / %100 e-posta alarmı (Ders 3'te bunu Terraform ile de yapacağız).
4. Terminalde:
   ```bash
   aws configure        # ya da Identity Center için: aws configure sso
   aws sts get-caller-identity
   ```

### Azure
```bash
az login
az account show --query "{abonelik:name, id:id}" -o table
```
Portal > Cost Management > Budgets: aylık bütçe ve e-posta alarmı.

> **Ücret uyarısı:** Her bulut uygulamasının sonunda `terraform destroy` çalıştır. AKS/EKS cluster'ları saatlik ücret
> çıkarır; demo biter bitmez sil.

## 7. Duman testi: her şey çalışıyor mu?

```bash
# 1. Docker
docker run --rm hello-world

# 2. Örnek uygulama (Docker'sız)
make venv && make test                     # "5 passed" görmelisin

# 3. İmaj
make build                                 # gorev-api:dev
docker run --rm -d -p 8000:8000 --name deneme gorev-api:dev
curl localhost:8000/health                 # {"status":"ok"}
docker rm -f deneme

# 4. Kubernetes
make cluster                               # 1-3 dakika sürer
kubectl get nodes                          # 3 node, hepsi Ready
make cluster-sil                           # şimdilik silebilirsin; Ders 6'da yeniden kuracağız
```

Dördü de çalıştıysa hazırsın. `make kontrol` çıktısının ve `kubectl get nodes` çıktısının ekran görüntüsünü
kurs kanalına paylaş.

## 8. Sık karşılaşılan sorunlar

| Belirti | Çözüm |
|---|---|
| kind kurulumunda kubelet açılmıyor, logda `cgroup v1` geçiyor | Yeni Kubernetes sürümleri cgroup v2 ister. Windows: `wsl --update`, sonra `wsl --shutdown`. Linux: Ubuntu 22.04 ya da üstü |
| `permission denied ... docker.sock` | Linux: `sudo usermod -aG docker $USER`, oturumu kapatıp aç |
| `Cannot connect to the Docker daemon` | Docker Desktop açık mı? WSL'de WSL Integration açık mı? |
| kind cluster'ı kurulurken `port 80 is already in use` | 80/443'ü kullanan servisi kapat (IIS, Skype, yerel nginx) ya da `kind-config.yaml`'da hostPort'u değiştir |
| Pod'lar `Pending`, `kubectl describe` "Insufficient memory" diyor | Docker'a ayrılan belleği artır |
| `ImagePullBackOff` ve imaj adı `gorev-api:dev` | Yerel imajı cluster'a yükle: `make load` |
| WSL'de her şey çok yavaş | Repo `/mnt/c/` altında olmasın, `~/` altına klonla |
| Apple Silicon'da `exec format error` | İmaj sadece amd64 için; `--platform linux/arm64` ya da çok mimarili imaj kullan |
| Terraform: `No valid credential sources found` | `aws configure` / `aws sso login` / `AWS_PROFILE` |
| Ders 11: Vagrant Apple Silicon'da açılmıyor | VirtualBox yerine VMware Fusion/Parallels sağlayıcısı ya da Ders 2 modülüyle 2 EC2 kullan |

## 9. Ders ders ne zaman ne lazım?

| Ders | Bu araçlar hazır olsun |
|---|---|
| 1 | Bu rehberdeki zorunlu araçlar, GitHub hesabı |
| 2-3 | Terraform, AWS CLI, Azure CLI, bulut hesapları + bütçe alarmı |
| 4-5 | Docker, Trivy, Docker Hub hesabı |
| 6-8 | kind, kubectl, Helm |
| 9-10 | GitHub fork'u, Docker Hub token'ı, cluster'da en az 6 GB boş bellek |
| 11 | Ansible, (isteğe bağlı) Vagrant + VirtualBox |
| 12 | Docker'a en az 8 GB bellek |
