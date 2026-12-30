variable "name_prefix" {
  description = "Name prefix applied to VPC resources."
  type        = string
  default     = "production-vpc"

  validation {
    condition     = length(trimspace(var.name_prefix)) > 0
    error_message = "name_prefix must not be empty."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC (prefix length /24 or larger recommended for multi-AZ subnetting)."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && tonumber(split("/", var.vpc_cidr)[1]) <= 24
    error_message = "vpc_cidr must be a valid IPv4 CIDR block with a prefix length of /24 or shorter (e.g., 10.0.0.0/16)."
  }
}

variable "az_count" {
  description = "Number of Availability Zones to span (2 or 3). Ignored when availability_zones is explicitly provided."
  type        = number
  default     = 3

  validation {
    condition     = contains([2, 3], var.az_count)
    error_message = "az_count must be either 2 or 3."
  }
}

variable "availability_zones" {
  description = "Optional explicit list of Availability Zones (length 2 or 3). When empty, the first az_count available AZs in the current region are used."
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.availability_zones) == 0 || contains([2, 3], length(var.availability_zones))
    error_message = "availability_zones must be empty or contain 2 or 3 zone names."
  }
}

variable "public_subnet_cidrs" {
  description = "Optional explicit list of public subnet CIDRs matching the AZ count. Derived from vpc_cidr when empty."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.public_subnet_cidrs : can(cidrhost(c, 0))])
    error_message = "All entries in public_subnet_cidrs must be valid IPv4 CIDR blocks."
  }
}

variable "private_subnet_cidrs" {
  description = "Optional explicit list of private subnet CIDRs matching the AZ count. Derived from vpc_cidr when empty."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.private_subnet_cidrs : can(cidrhost(c, 0))])
    error_message = "All entries in private_subnet_cidrs must be valid IPv4 CIDR blocks."
  }
}

variable "database_subnet_cidrs" {
  description = "Optional explicit list of isolated database subnet CIDRs matching the AZ count. Derived from vpc_cidr when empty."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.database_subnet_cidrs : can(cidrhost(c, 0))])
    error_message = "All entries in database_subnet_cidrs must be valid IPv4 CIDR blocks."
  }
}

variable "map_public_ip_on_launch" {
  description = "Whether instances launched in public subnets receive a public IPv4 address automatically."
  type        = bool
  default     = false
}

variable "create_database_subnets" {
  description = "Create isolated database subnets with a dedicated route table (no IGW or NAT route)."
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Provision NAT Gateways for outbound internet access from private subnets."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "When true, share a single NAT Gateway across all private subnets to reduce cost (trades off cross-AZ resilience)."
  type        = bool
  default     = false
}

variable "enable_s3_endpoint" {
  description = "Provision a Gateway VPC endpoint for Amazon S3."
  type        = bool
  default     = true
}

variable "enable_dynamodb_endpoint" {
  description = "Provision a Gateway VPC endpoint for Amazon DynamoDB."
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs delivered to CloudWatch Logs."
  type        = bool
  default     = true
}

variable "flow_log_traffic_type" {
  description = "Type of traffic to capture in VPC Flow Logs (ACCEPT, REJECT, or ALL)."
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ACCEPT", "REJECT", "ALL"], var.flow_log_traffic_type)
    error_message = "flow_log_traffic_type must be one of ACCEPT, REJECT, or ALL."
  }
}

variable "flow_log_retention_days" {
  description = "CloudWatch Logs retention period (in days) for VPC Flow Logs."
  type        = number
  default     = 30

  validation {
    condition = contains([
      1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180,
      365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653
    ], var.flow_log_retention_days)
    error_message = "flow_log_retention_days must be a valid CloudWatch Logs retention value."
  }
}

variable "flow_log_kms_key_id" {
  description = "Optional KMS key ARN to encrypt the VPC Flow Logs CloudWatch log group."
  type        = string
  default     = null
}

variable "cluster_name_for_tags" {
  description = "Optional EKS cluster name used to add Kubernetes subnet discovery tags."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags applied to all taggable resources."
  type        = map(string)
  default     = {}
}
