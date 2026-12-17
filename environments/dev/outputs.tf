output "vpc_id" {
  description = "ID of the provisioned VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.vpc.private_subnet_ids
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway, if enabled."
  value       = module.vpc.nat_gateway_id
}

output "s3_endpoint_id" {
  description = "ID of the S3 Gateway VPC Endpoint."
  value       = module.vpc.s3_endpoint_id
}
