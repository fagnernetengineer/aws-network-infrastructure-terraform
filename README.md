# AWS Network Infrastructure with Terraform

**Author:** Fagner Rodrigues Souto  
**Focus:** Cloud Networking | Infrastructure as Code | AWS | Terraform

[![Terraform Validation](https://github.com/fagnernetengineer/aws-network-infrastructure-terraform/actions/workflows/terraform-validation.yml/badge.svg)](https://github.com/fagnernetengineer/aws-network-infrastructure-terraform/actions/workflows/terraform-validation.yml)

![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonwebservices)
![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?logo=terraform)
![License](https://img.shields.io/badge/License-MIT-green)

![Jenkins](https://img.shields.io/badge/Jenkins-Planned-D24939?logo=jenkins)
![Docker](https://img.shields.io/badge/Docker-Planned-2496ED?logo=docker)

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

```mermaid
flowchart TB
    INTERNET((Internet))

    subgraph AWS["AWS Cloud - us-east-1"]

        subgraph VPC["Amazon VPC - 10.10.0.0/16"]

            IGW["Internet Gateway"]

            subgraph AZ1["Availability Zone - us-east-1a"]
                subgraph PUB1["Public Subnet - 10.10.1.0/24"]
                    NAT["NAT Gateway + Elastic IP"]
                end

                subgraph PRIV1["Private Subnet - 10.10.11.0/24"]
                    RT1["Private Route Table 01"]
                end
            end

            subgraph AZ2["Availability Zone - us-east-1b"]
                subgraph PUB2["Public Subnet - 10.10.2.0/24"]
                    PUBLIC2["Public Network"]
                end

                subgraph PRIV2["Private Subnet - 10.10.12.0/24"]
                    RT2["Private Route Table 02"]
                end
            end

            PUBRT["Shared Public Route Table"]
            S3EP["S3 Gateway Endpoint"]
            SG["Baseline Security Group"]
            FLOW["VPC Flow Logs"]

        end

        CW["Amazon CloudWatch Logs"]
        S3["Amazon S3"]
        IAM["IAM Role and Policy"]

    end

    INTERNET --- IGW
    PUBRT -->|Default Route| IGW
    NAT --> PUBRT
    PUBLIC2 --> PUBRT

    RT1 -->|Default Route| NAT
    RT2 -->|Default Route| NAT

    RT1 --> S3EP
    RT2 --> S3EP
    PUBRT --> S3EP
    S3EP --> S3

    FLOW --> CW
    IAM -.-> FLOW

    style AWS fill:#fff7ed,stroke:#ff9900,color:#232f3e
    style VPC fill:#f5f3ff,stroke:#844fba,color:#232f3e
    style AZ1 fill:#ffffff,stroke:#64748b,color:#232f3e
    style AZ2 fill:#ffffff,stroke:#64748b,color:#232f3e
    style PUB1 fill:#dcfce7,stroke:#16a34a,color:#166534
    style PUB2 fill:#dcfce7,stroke:#16a34a,color:#166534
    style PRIV1 fill:#dbeafe,stroke:#2563eb,color:#1e40af
    style PRIV2 fill:#dbeafe,stroke:#2563eb,color:#1e40af
    style NAT fill:#ff9900,stroke:#d97706,color:#232f3e
    style IGW fill:#844fba,stroke:#844fba,color:#ffffff
    style S3EP fill:#dcfce7,stroke:#16a34a,color:#166534
    style CW fill:#fce7f3,stroke:#db2777,color:#831843
```
### Network Addressing Plan

| Resource | CIDR Block | Availability Zone |
|---|---|---|
| Amazon VPC | 10.10.0.0/16 | Regional |
| Public Subnet 01 | 10.10.1.0/24 | us-east-1a |
| Public Subnet 02 | 10.10.2.0/24 | us-east-1b |
| Private Subnet 01 | 10.10.11.0/24 | us-east-1a |
| Private Subnet 02 | 10.10.12.0/24 | us-east-1b |

### Routing Strategy

| Route Table | Destination | Target |
|---|---|---|
| Public | 0.0.0.0/0 | Internet Gateway |
| Private AZ-1 | 0.0.0.0/0 | NAT Gateway |
| Private AZ-2 | 0.0.0.0/0 | NAT Gateway |
| Public and Private | S3 Prefix List | S3 Gateway Endpoint |
| All | 10.10.0.0/16 | Local |

### Architecture Design Decisions

- Multi-AZ subnet architecture.
- Centralized outbound internet connectivity.
- Reusable Terraform networking module.
- Private access to Amazon S3 through a Gateway Endpoint.
- Network observability through VPC Flow Logs.
- Baseline security group with no inbound access.
- Automated Terraform validation through GitHub Actions.

### High Availability Considerations

This lab uses a single NAT Gateway to reduce operational costs.
A production-grade architecture should evaluate deploying one
NAT Gateway per Availability Zone to eliminate the single-AZ
dependency and reduce cross-AZ traffic.

The diagram represents the intended infrastructure design.
AWS deployment and connectivity testing are pending.
## Repository layout

## CI/CD Pipeline Architecture

The following diagram represents the target enterprise CI/CD
architecture for managing infrastructure changes using GitHub,
Jenkins, Terraform, and automated security validation.

**Implementation Status:** Planned / In Progress.

```mermaid
flowchart TD
    A["Cloud Network Engineer<br/>VS Code + Terraform"]
    B["Git - Feature Branch"]
    C["GitHub Pull Request"]

    A --> B
    B -->|Commit and Push| C

    subgraph CI["Jenkins - Continuous Integration"]
        D["Checkout Source Code"]
        E["Terraform Format"]
        F["Terraform Init and Validate"]
        G["Terraform Mock Tests"]
        H["Checkov Security Scan"]

        D --> E --> F --> G --> H
    end

    C --> D
    H --> I{"Pipeline Passed?"}

    I -->|No| A
    I -->|Yes| J{"Peer Review"}

    J -->|Request Changes| A
    J -->|Approved| K["Merge to Main"]

    subgraph CD["Jenkins - Continuous Delivery"]
        L["Deployment Plan"]
        M{"Manager Approval"}
        N["Simulated Deployment"]

        L --> M
        M -->|Approved| N
    end

    K --> L
    M -->|Rejected| O["Deployment Aborted"]

    N -.-> P["AWS Infrastructure - Future"]
    P -.-> Q["Local Terraform State"]

    style CI fill:#fff7ed,stroke:#D24939,color:#232f3e
    style CD fill:#eff6ff,stroke:#2563eb,color:#232f3e
    style A fill:#dbeafe,stroke:#2563eb,color:#232f3e
    style K fill:#dcfce7,stroke:#16a34a,color:#232f3e
    style P fill:#ffedd5,stroke:#FF9900,color:#232f3e
    style J fill:#fef3c7,stroke:#d97706,color:#232f3e
    style M fill:#fef3c7,stroke:#d97706,color:#232f3e
    style O fill:#fee2e2,stroke:#dc2626,color:#232f3e
```

### CI/CD Technology Stack

| Technology | Purpose | Status |
|---|---|---|
| Git | Version control | Implemented |
| GitHub | Source code repository | Implemented |
| GitHub Actions | Automated Terraform validation | Implemented |
| Terraform | Infrastructure as Code | Implemented |
| Docker | Local container runtime | Planned |
| Jenkins | CI/CD orchestration | Planned |
| Terraform Mock Tests | Automated infrastructure testing | Planned |
| Checkov | Infrastructure security scanning | Planned |
| AWS | Cloud infrastructure deployment | Planned |

### Change Management Workflow

1. Create a feature branch.
2. Implement infrastructure changes.
3. Commit and push changes to GitHub.
4. Open a Pull Request.
5. Execute automated Jenkins CI validation.
6. Perform technical peer review.
7. Approve and merge changes into the main branch.
8. Generate and review the deployment plan.
9. Request manual deployment approval.
10. Execute the simulated deployment.

### Security and Governance

- Separation of development and approval responsibilities.
- Pull Request-based infrastructure changes.
- Automated code and security validation.
- Manual approval before deployment.
- Infrastructure change traceability.
- Protected Terraform State files.
- Future migration to Amazon S3 Remote State.

### Lab Environment

Jenkins will run locally using Docker.
Terraform State will initially remain local.

The initial pipeline will use mocked infrastructure tests
and simulated deployment stages without AWS credentials
or cloud infrastructure costs.

Real Terraform Plan and Apply operations against AWS
will be introduced in a future implementation phase.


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
