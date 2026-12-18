variable "name" {
  description = "Kaynak adlarının ön eki"
  type        = string
}

variable "environment" {
  description = "Ortam adı (dev, test, prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC adres aralığı"
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet adres aralığı"
  type        = string
  default     = "10.10.1.0/24"
}

variable "instance_type" {
  description = "EC2 tipi (Free Tier için t3.micro)"
  type        = string
  default     = "t3.micro"
}

variable "allowed_ssh_cidr" {
  description = "SSH'a izin verilen adres aralığı. Kendi IP'n: curl -s https://checkip.amazonaws.com"
  type        = string
  # DERS 2: Checkov bunu yakalar (CKV_AWS_24). Varsayılanı kaldırıp kendi IP'ni /32 olarak ver.
  default = "0.0.0.0/0"
}

variable "ssh_public_key" {
  description = "EC2'ye eklenecek SSH public key içeriği (~/.ssh/id_ed25519.pub)"
  type        = string
}

variable "tags" {
  description = "Tüm kaynaklara eklenecek ek tag'ler"
  type        = map(string)
  default     = {}
}
