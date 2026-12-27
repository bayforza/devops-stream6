variable "name" {
  description = "Kaynak adlarının ön eki"
  type        = string
}

variable "environment" {
  description = "Ortam adı"
  type        = string

  validation {
    condition     = contains(["dev", "test", "staging", "prod"], var.environment)
    error_message = "environment şunlardan biri olmalı: dev, test, staging, prod."
  }
}

variable "vpc_cidr" {
  description = "VPC adres aralığı"
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet adres aralıkları; her biri ayrı bir availability zone'a yerleşir"
  type        = list(string)
  default     = ["10.10.1.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) > 0
    error_message = "En az bir subnet gerekli."
  }
}

variable "instance_count" {
  description = "Kurulacak EC2 sayısı"
  type        = number
  default     = 1
}

variable "instance_type" {
  description = "EC2 tipi"
  type        = string
  default     = "t3.micro"
}

variable "allowed_ssh_cidrs" {
  description = "SSH'a izin verilen adresler (ör. [\"203.0.113.10/32\"]). Boşsa 22 portu açılmaz."
  type        = list(string)
  default     = []

  validation {
    condition     = !contains(var.allowed_ssh_cidrs, "0.0.0.0/0")
    error_message = "SSH tüm internete açılamaz; kendi adresini /32 olarak ver."
  }
}

variable "ssh_public_key" {
  description = "EC2'ye eklenecek SSH public key içeriği"
  type        = string
  default     = null
}

variable "user_data" {
  description = "İlk açılışta çalışacak script"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tüm kaynaklara eklenecek ek tag'ler"
  type        = map(string)
  default     = {}
}
