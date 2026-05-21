terraform {
  required_version = ">= 1.12.0"
  backend "s3" {
    bucket  = "tmp"
    key     = "tmp.tfstate"
    region  = "ap-northeast-1"
    profile = "tmp"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.82.2"
    }
  }
}

provider "aws" {
  region  = "ap-northeast-1"
  profile = "tmp"

  default_tags {
    tags = {
      Environment = var.env
      ManagedBy   = "Terraform"
      CodeOwner   = var.codeowner
    }
  }
}