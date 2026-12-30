terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "../.."

  name_prefix              = var.name_prefix
  vpc_cidr                 = var.vpc_cidr
  az_count                 = 3
  create_database_subnets  = true
  single_nat_gateway       = var.single_nat_gateway
  enable_nat_gateway       = true
  enable_s3_endpoint       = true
  enable_dynamodb_endpoint = true
  enable_flow_logs         = true
  flow_log_retention_days  = 30
  cluster_name_for_tags    = var.cluster_name

  tags = {
    Environment = var.environment
    Owner       = "platform-team"
  }
}
