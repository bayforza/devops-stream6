#!/usr/bin/env bash
# Lab ortamı kontrolü: gerekli araçlar kurulu mu, Docker çalışıyor mu?
# Kullanım: bash scripts/lab-kontrol.sh
set -u

ok=0; eksik=0
yesil() { printf "\033[32m%s\033[0m\n" "$*"; }
kirmizi() { printf "\033[31m%s\033[0m\n" "$*"; }
sari() { printf "\033[33m%s\033[0m\n" "$*"; }

kontrol() { # ad, sürüm komutu, hangi ders
  local ad=$1 cmd=$2 ders=$3
  if command -v "$ad" >/dev/null 2>&1; then
    printf "  %-10s " "$ad"; yesil "$(eval "$cmd" 2>/dev/null | head -1)"; ok=$((ok+1))
  else
    printf "  %-10s " "$ad"; kirmizi "YOK (gerekli: $ders)"; eksik=$((eksik+1))
  fi
}

echo "== Zorunlu araçlar (Ders 1 öncesi) =="
kontrol git       "git --version"                      "tüm dersler"
kontrol docker    "docker --version"                   "Ders 4-5"
kontrol kubectl   "kubectl version --client"           "Ders 6-12"
kontrol kind      "kind version"                       "Ders 6-12"
kontrol helm      "helm version --short"               "Ders 8-12"
kontrol terraform "terraform version"                  "Ders 2-3"
kontrol python3   "python3 --version"                  "örnek uygulama, Ansible"
kontrol make      "make --version"                     "yardımcı komutlar"

echo "== Dersin içinde kurulacaklar (şimdilik yoksa sorun değil) =="
kontrol aws       "aws --version"                      "Ders 2-3"
kontrol az        "az version -o tsv"                  "Ders 3, 8"
kontrol trivy     "trivy --version"                    "Ders 5, 10"
kontrol ansible   "ansible --version"                  "Ders 11"
kontrol vagrant   "vagrant --version"                  "Ders 11 (isteğe bağlı)"
kontrol checkov   "checkov --version"                  "Ders 2"

echo "== Docker servisi =="
if docker info >/dev/null 2>&1; then
  yesil "  Docker çalışıyor"
  mem=$(docker info --format '{{.MemTotal}}' 2>/dev/null || echo 0)
  if [ "${mem:-0}" -lt 6000000000 ] 2>/dev/null; then
    sari "  Docker'a ayrılan bellek 6 GB'tan az. Ders 12 için en az 8 GB önerilir."
  fi
else
  kirmizi "  Docker çalışmıyor ya da yetki yok (Linux'ta: sudo usermod -aG docker \$USER, sonra oturumu yeniden aç)"
fi

echo
echo "Bulunan: $ok, eksik: $eksik"
[ "$eksik" -eq 0 ] && yesil "Hazırsın." || sari "Eksik araçlar için docs/lab-kurulum-rehberi.md dosyasına bak."
