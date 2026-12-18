terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "eu-central-1" # Frankfurt: Türkiye'ye en yakın AWS bölgelerinden
}

variable "my_ip_cidr" {
  description = "Kendi IP adresin /32 ile (ör. 85.100.10.20/32)"
  type        = string
}

module "web" {
  source = "../../modules/vpc-ec2"

  name               = "rd"
  environment        = "test"
  vpc_cidr           = "10.20.0.0/16"
  public_subnet_cidr = "10.20.1.0/24"
  instance_type      = "t3.small"
  allowed_ssh_cidr   = var.my_ip_cidr
  ssh_public_key     = file(pathexpand("~/.ssh/id_ed25519.pub"))
}

output "public_ip" {
  value = module.web.public_ip
}

output "ssh_command" {
  value = module.web.ssh_command
}
