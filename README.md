# AWS Network Infrastructure with Terraform

**Author:** Fagner Rodrigues Souto  
**Focus:** Cloud Networking | Infrastructure as Code | AWS | Terraform

[![Terraform Validation](https://github.com/fagnernetengineer/aws-network-infrastructure-terraform/actions/workflows/terraform-validation.yml/badge.svg)](https://github.com/fagnernetengineer/aws-network-infrastructure-terraform/actions/workflows/terraform-validation.yml)

![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonwebservices)
![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?logo=terraform)
![License](https://img.shields.io/badge/License-MIT-green)

A modular Terraform project that provisions a foundational AWS network across
two Availability Zones. It is designed as a reproducible engineering lab and
as a demonstration of Infrastructure as Code practices.

## Architecture

- One configurable Amazon VPC
- Two public and two private subnets across two Availability Zones
- Internet Gateway for public subnet connectivity
- One NAT Gateway for private subnet outbound connectivity (lab cost profile)
- Separate public and private route tables
- Baseline security group with no inbound rules
- Optional VPC Flow Logs delivered to CloudWatch Logs
- GitHub Actions workflow for Terraform formatting and validation

See [architecture/network-design.md](architecture/network-design.md).

## Repository layout

```text
.github/workflows/       # CI validation
architecture/            # Design documentation
environments/dev/         # Environment-specific configuration
modules/vpc/              # Reusable VPC module
```

## Prerequisites

- Terraform >= 1.6
- AWS account and credentials configured locally
- AWS permissions to create VPC, subnet, route, NAT Gateway, Elastic IP,
  security group, IAM role/policy, and CloudWatch log resources
- AWS CLI (recommended)

Do not commit credentials, state files, or real `.tfvars` files.

## Deploy

From the repository root:

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` if required, then run:

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
terraform apply
```

Review the plan carefully before applying. NAT Gateway, Elastic IP, and
CloudWatch Logs can incur charges. This lab uses one NAT Gateway to reduce
costs; it is not a multi-AZ highly available NAT design.

To remove the lab resources:

```bash
terraform destroy
```

Run destroy from `environments/dev` and review the plan before confirming.

## Design decisions

- The VPC module is reusable and receives CIDRs and project metadata as inputs.
- Subnet CIDRs and Availability Zones are configurable.
- Public subnets use a route to the Internet Gateway.
- Private subnets use a default route through the NAT Gateway when enabled.
- The baseline security group intentionally has no inbound access rules.
- Flow Logs can be enabled or disabled through variables.
- The S3 gateway endpoint avoids routing S3 traffic through the NAT Gateway.

## Cost and security notes

This is a learning environment, not a production-ready landing zone.
NAT Gateway hourly and data-processing charges may apply. CloudWatch Logs
ingestion and storage may also incur charges when Flow Logs are enabled.
Disable NAT and Flow Logs when they are not needed, and destroy the lab after
testing.

No SSH/RDP ingress is opened by default. Add narrowly scoped rules only when
there is a specific use case. Never use `0.0.0.0/0` for administrative access.

## Validation

The GitHub Actions workflow runs Terraform formatting and validation on
pushes and pull requests. It does not deploy infrastructure and does not
require AWS credentials.

## Roadmap

- [ ] Add remote state with encrypted S3 backend and state locking
- [ ] Add VPC endpoints for selected AWS services
- [ ] Add multi-NAT high-availability option
- [ ] Add automated security scanning
- [ ] Add integration tests and deployment pipeline
