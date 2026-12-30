# Complete VPC Example

Calls the root module (`../..`) with 3 Availability Zones, public/private/isolated database subnets, per-AZ NAT Gateways (toggleable via `single_nat_gateway`), S3 and DynamoDB gateway endpoints, VPC Flow Logs to CloudWatch Logs, and EKS subnet discovery tags.

## Usage

```bash
terraform init
terraform plan
terraform apply
```

> **Cost note:** Deploying 3 NAT Gateways incurs hourly NAT Gateway charges plus per-GB data processing fees in each AZ. Set `single_nat_gateway = true` for non-critical or lower-cost environments.

## Connecting to EKS

Pass `vpc_id`, `private_subnet_ids`, and optionally `public_subnet_ids` from this example's outputs into [terraform-aws-eks-production-cluster](https://github.com/tayyabmasood911/terraform-aws-eks-production-cluster).
