# The AWS Provider is the "translator" between open-source Terraform
# and the AWS API (Week 9, Tuesday, Slide 02).
terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "week9-iac-cicd-demo"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
