terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "logs_bucket" {
  source = "../../"

  bucket_name = "ledger-access-logs"
  environment = "production"
  owner       = "sre"
  cost_center = "CC-1042"

  tags = {
    Service   = "ledger"
    Retention = "30d"
  }

  # logging_target_bucket omitido — este bucket é o destino dos logs
  # de outros buckets, não consome logging dele mesmo.
}

output "logs_bucket_id" {
  value = module.logs_bucket.bucket_id
}
