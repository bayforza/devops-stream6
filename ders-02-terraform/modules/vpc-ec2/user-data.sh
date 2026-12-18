#!/bin/bash
# EC2 ilk açılışta çalışır: nginx kurar ve ortam bilgisini gösteren bir sayfa yazar.
dnf install -y nginx
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
echo "<h1>Robot Dreams DevOps - Terraform ile kuruldu</h1><p>Instance: $IID</p>" > /usr/share/nginx/html/index.html
systemctl enable --now nginx
