# terraform-aws-production-vpc

<p align="center">
  <img src="docs/images/architecture-white.jpg" alt="AWS VPC architecture diagram" width="100%" />
</p>

Reusable Terraform module that provisions an AWS VPC across 2 or 3 Availability Zones with public subnets, private subnets, optional isolated database subnets, NAT Gateways, Gateway VPC endpoints, and VPC Flow Logs to CloudWatch Logs.

> **Status & Scope:** This module has been formatted and validated statically with Terraform (`terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate`) and pytest checks. It has **not** been live-deployed or load-tested against an AWS account in this repository. Always run `terraform plan` and review resources and costs before applying in your own AWS account.

## What Is Included

- **VPC** with DNS hostnames and DNS support enabled (`aws_vpc.main`)
- **Internet Gateway** (`aws_internet_gateway.main`) and public route table (`0.0.0.0/0` -> IGW)
- **Public & private subnets** across 2 or 3 Availability Zones (`az_count` or explicit `availability_zones`), with optional EKS subnet discovery tags (`cluster_name_for_tags`)
- **Optional isolated database subnets** (`create_database_subnets = true`) with a dedicated route table containing no IGW or NAT routes
- **NAT Gateways & Elastic IPs** (`enable_nat_gateway`), supporting either one NAT Gateway per AZ (default) or a single shared NAT Gateway (`single_nat_gateway = true`)
- **Gateway VPC Endpoints** for S3 (`enable_s3_endpoint = true` by default) and optional DynamoDB (`enable_dynamodb_endpoint = false`)
- **VPC Flow Logs** (`enable_flow_logs = true`) delivering to a CloudWatch Logs group with configurable retention, traffic type, optional KMS key ARN, and IAM role
- **Remote state example** in [`backend.tf.example`](backend.tf.example) (S3 + DynamoDB locking)
- **Complete usage example** in [`examples/complete/`](examples/complete/)

## Companion Repository

This module outputs `vpc_id`, `private_subnet_ids`, and `public_subnet_ids` designed to feed directly into:

- [terraform-aws-eks-production-cluster](https://github.com/tayyabmasood911/terraform-aws-eks-production-cluster)

## Repository Layout

```text
.
|-- .github/workflows/ci.yml   # terraform fmt, validate (root + example), and pytest
|-- docs/images/               # Architecture visuals
|-- examples/complete/         # Working example invoking the root module
|-- tests/test_validation.py   # Static integrity and security hygiene checks
|-- backend.tf.example         # Example S3 + DynamoDB backend configuration
|-- main.tf                    # VPC, subnets, IGW, NAT Gateways, routes, flow logs
|-- outputs.tf                 # Module outputs
|-- variables.tf               # Typed inputs with validation blocks
|-- versions.tf                # Terraform and AWS provider constraints
|-- vpc_endpoints.tf           # S3 and optional DynamoDB gateway endpoints
`-- Makefile                   # Local fmt, validate, test, docs, clean targets
```

## Requirements

| Name | Version |
| :--- | :--- |
| Terraform | `>= 1.5.0` |
| `hashicorp/aws` | `>= 5.0, < 6.0` |

## Usage

```hcl
module "vpc" {
  source = "git::https://github.com/tayyabmasood911/terraform-aws-production-vpc.git?ref=main"

  name_prefix              = "my-app-vpc"
  vpc_cidr                 = "10.0.0.0/16"
  az_count                 = 3
  create_database_subnets  = true
  single_nat_gateway       = false
  enable_s3_endpoint       = true
  enable_dynamodb_endpoint = true
  enable_flow_logs         = true
  flow_log_retention_days  = 30
  cluster_name_for_tags    = "my-app-eks"

  tags = {
    Environment = "staging"
  }
}
```

## Cost Note

- **NAT Gateways** are billed hourly per gateway plus per-GB data processing. Three NAT Gateways across 3 AZs cost significantly more than one; set `single_nat_gateway = true` when cross-AZ NAT isolation is not required (or `enable_nat_gateway = false` if no outbound internet access is needed from private subnets).
- **VPC Flow Logs** incur CloudWatch Logs ingestion and storage charges based on traffic volume and `flow_log_retention_days`.
- **Gateway VPC Endpoints** (S3 and DynamoDB) have no hourly charge and avoid routing that traffic through NAT Gateways.

## Inputs

| Name | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `name_prefix` | `string` | `"production-vpc"` | Name prefix applied to VPC resources. |
| `vpc_cidr` | `string` | `"10.0.0.0/16"` | IPv4 CIDR block for the VPC (`/24` or shorter). |
| `az_count` | `number` | `3` | Number of Availability Zones (`2` or `3`) when `availability_zones` is empty. |
| `availability_zones` | `list(string)` | `[]` | Explicit list of 2 or 3 Availability Zones. |
| `public_subnet_cidrs` | `list(string)` | `[]` | Optional explicit public subnet CIDRs. |
| `private_subnet_cidrs` | `list(string)` | `[]` | Optional explicit private subnet CIDRs. |
| `database_subnet_cidrs` | `list(string)` | `[]` | Optional explicit database subnet CIDRs. |
| `map_public_ip_on_launch` | `bool` | `false` | Auto-assign public IPv4 addresses on public subnet launches. |
| `create_database_subnets` | `bool` | `false` | Create isolated database subnets and route table. |
| `enable_nat_gateway` | `bool` | `true` | Provision NAT Gateways for private subnets. |
| `single_nat_gateway` | `bool` | `false` | Use one shared NAT Gateway instead of one per AZ. |
| `enable_s3_endpoint` | `bool` | `true` | Create an S3 Gateway VPC endpoint. |
| `enable_dynamodb_endpoint` | `bool` | `false` | Create a DynamoDB Gateway VPC endpoint. |
| `enable_flow_logs` | `bool` | `true` | Enable VPC Flow Logs to CloudWatch Logs. |
| `flow_log_traffic_type` | `string` | `"ALL"` | Traffic captured (`ACCEPT`, `REJECT`, or `ALL`). |
| `flow_log_retention_days` | `number` | `30` | CloudWatch Logs retention period in days. |
| `flow_log_kms_key_id` | `string` | `null` | Optional KMS key ARN for Flow Logs log group encryption. |
| `cluster_name_for_tags` | `string` | `null` | Optional EKS cluster name for subnet discovery tags. |
| `tags` | `map(string)` | `{}` | Additional tags for all taggable resources. |

## Outputs

| Name | Description |
| :--- | :--- |
| `vpc_id` | ID of the VPC. |
| `vpc_cidr` | IPv4 CIDR block of the VPC. |
| `availability_zones` | Availability Zones used by the subnets. |
| `public_subnet_ids` | IDs of the public subnets. |
| `private_subnet_ids` | IDs of the private subnets. |
| `database_subnet_ids` | IDs of the isolated database subnets (empty when disabled). |
| `nat_gateway_ids` | IDs of the NAT Gateways. |
| `nat_public_ips` | Public Elastic IPs attached to the NAT Gateways. |
| `igw_id` | ID of the Internet Gateway. |
| `route_table_ids` | Map containing `public`, `private`, and `database` route table IDs. |
| `flow_log_id` | ID of the VPC Flow Log (`null` when disabled). |
| `flow_log_group_arn` | ARN of the CloudWatch Logs group (`null` when disabled). |
| `s3_endpoint_id` | ID of the S3 Gateway VPC endpoint (`null` when disabled). |
| `dynamodb_endpoint_id` | ID of the DynamoDB Gateway VPC endpoint (`null` when disabled). |

## Local Verification

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
pytest -v
```

Equivalent `make` targets: `make fmt`, `make fmt-check`, `make validate`, `make test`, `make docs`, `make clean`.

## Security

See [SECURITY.md](SECURITY.md) for vulnerability reporting guidelines. Default settings disable `map_public_ip_on_launch` on public subnets and leave database subnets isolated without internet routes.

## License

MIT — see [LICENSE](LICENSE).
