variable "aws_region" {
  description = "AWS region for the example VPC."
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  description = "Name prefix for VPC resources."
  type        = string
  default     = "app-prod-vpc"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "environment" {
  description = "Deployment environment label."
  type        = string
  default     = "production"
}

variable "single_nat_gateway" {
  description = "Set true to deploy one shared NAT Gateway instead of one per AZ."
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "Optional EKS cluster name for subnet discovery tags."
  type        = string
  default     = "app-prod-eks"
}
