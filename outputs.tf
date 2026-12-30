output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "IPv4 CIDR block of the VPC."
  value       = aws_vpc.main.cidr_block
}

output "availability_zones" {
  description = "Availability Zones used by the VPC subnets."
  value       = local.azs
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  description = "IDs of the isolated database subnets (empty when create_database_subnets is false)."
  value       = aws_subnet.database[*].id
}

output "nat_gateway_ids" {
  description = "IDs of the NAT Gateways."
  value       = aws_nat_gateway.main[*].id
}

output "nat_public_ips" {
  description = "Public Elastic IP addresses assigned to the NAT Gateways."
  value       = aws_eip.nat[*].public_ip
}

output "igw_id" {
  description = "ID of the Internet Gateway."
  value       = aws_internet_gateway.main.id
}

output "route_table_ids" {
  description = "Map of route table IDs grouped by subnet tier."
  value = {
    public   = aws_route_table.public.id
    private  = aws_route_table.private[*].id
    database = aws_route_table.database[*].id
  }
}

output "flow_log_id" {
  description = "ID of the VPC Flow Log (null when enable_flow_logs is false)."
  value       = var.enable_flow_logs ? aws_flow_log.main[0].id : null
}

output "flow_log_group_arn" {
  description = "ARN of the CloudWatch Logs group for VPC Flow Logs (null when enable_flow_logs is false)."
  value       = var.enable_flow_logs ? aws_cloudwatch_log_group.flow_logs[0].arn : null
}

output "s3_endpoint_id" {
  description = "ID of the S3 Gateway VPC Endpoint (null when disabled)."
  value       = var.enable_s3_endpoint ? aws_vpc_endpoint.s3[0].id : null
}

output "dynamodb_endpoint_id" {
  description = "ID of the DynamoDB Gateway VPC Endpoint (null when disabled)."
  value       = var.enable_dynamodb_endpoint ? aws_vpc_endpoint.dynamodb[0].id : null
}
