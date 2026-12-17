# Network Design

## Scope

This lab deploys a single VPC spanning two Availability Zones. Each AZ contains
one public subnet and one private subnet.

## Address plan

| Component | CIDR |
|---|---|
| VPC | 10.10.0.0/16 |
| Public subnet AZ-1 | 10.10.1.0/24 |
| Public subnet AZ-2 | 10.10.2.0/24 |
| Private subnet AZ-1 | 10.10.11.0/24 |
| Private subnet AZ-2 | 10.10.12.0/24 |

The CIDRs are examples and can be changed through environment variables.

## Traffic flows

- Public subnet outbound traffic: `0.0.0.0/0` -> Internet Gateway.
- Private subnet outbound traffic: `0.0.0.0/0` -> NAT Gateway, when enabled.
- S3 traffic: routed through the regional S3 Gateway Endpoint.
- Inbound traffic: not permitted by the baseline security group.

## Availability and cost trade-off

The lab creates one NAT Gateway in the first public subnet to limit hourly
charges. This introduces an AZ dependency and is not the recommended
high-availability production pattern. A production design would generally
deploy a NAT Gateway per AZ and keep private subnet default routes AZ-local.

## Observability

VPC Flow Logs are optionally delivered to CloudWatch Logs. The configured
retention period is short for lab cost control. Flow Logs are useful for
network troubleshooting and traffic analysis, but they are not packet captures.
