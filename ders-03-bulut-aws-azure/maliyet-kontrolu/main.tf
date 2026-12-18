# Mini görev: AWS'de aylık bütçe alarmı. Gerçek harcama %80'i, tahmin %100'ü geçince e-posta gönderir.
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
  region = "us-east-1" # Budgets global bir servis; us-east-1 ile çalışmak en sorunsuzu
}

variable "alarm_email" {
  description = "Bütçe alarmlarının gideceği e-posta adresi"
  type        = string
}

variable "monthly_limit_usd" {
  type    = string
  default = "5"
}

resource "aws_budgets_budget" "monthly" {
  name         = "rd-lab-aylik-butce"
  budget_type  = "COST"
  limit_amount = var.monthly_limit_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.alarm_email]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.alarm_email]
  }
}
