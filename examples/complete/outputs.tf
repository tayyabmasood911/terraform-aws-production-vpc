output "vpc_id" {
  description = "ID of the created VPC."
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the created VPC."
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.vpc.private_subnet_ids
}

output "database_subnet_ids" {
  description = "IDs of the isolated database subnets."
  value       = module.vpc.database_subnet_ids
}

output "nat_gateway_ids" {
  description = "IDs of the NAT Gateways."
  value       = module.vpc.nat_gateway_ids
}

output "igw_id" {
  description = "ID of the Internet Gateway."
  value       = module.vpc.igw_id
}

output "route_table_ids" {
  description = "Route table IDs by tier."
  value       = module.vpc.route_table_ids
}

output "flow_log_id" {
  description = "ID of the VPC Flow Log."
  value       = module.vpc.flow_log_id
}
