terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "project" {
  description = "Proje adı"
  type        = string
}

variable "my_ip_cidr" {
  description = "SSH için kendi IP adresin /32 ile (curl -s https://checkip.amazonaws.com)"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key içeriği (cat ~/.ssh/id_ed25519.pub)"
  type        = string
}

provider "aws" {
  region = var.region
}

module "web" {
  source = "../modules/vpc-ec2"

  name                = var.project
  environment         = "dev"
  vpc_cidr            = "10.10.0.0/16"
  public_subnet_cidrs = ["10.10.1.0/24", "10.10.2.0/24"]
  instance_count      = 1
  allowed_ssh_cidrs   = [var.my_ip_cidr]
  ssh_public_key      = var.ssh_public_key

  user_data = <<-EOT
    #!/bin/bash
    dnf install -y nginx
    systemctl enable --now nginx
  EOT

  tags = { Owner = "ekip-adi" }
}

output "public_ips" {
  value = module.web.public_ips
}
