# Remote state için S3 bucket. Proje başına bir kez kurulur; kendi state dosyası yereldir, onu sakla.
terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

variable "bucket_prefix" {
  description = "Bucket adının ön eki (küçük harf, rakam ve tire)"
  type        = string
}

variable "region" {
  type    = string
  default = "eu-central-1"
}

provider "aws" {
  region = var.region
}

resource "random_id" "suffix" {
  byte_length = 3
}

resource "aws_s3_bucket" "state" {
  bucket = "${var.bucket_prefix}-tfstate-${random_id.suffix.hex}"
  tags   = { Project = var.bucket_prefix, ManagedBy = "terraform" }

  lifecycle {
    prevent_destroy = true # state bucket'ı yanlışlıkla silinmesin
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled" # yanlış apply'dan sonra eski state'e dönebilmek için
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "bucket" {
  value = aws_s3_bucket.state.bucket
}
