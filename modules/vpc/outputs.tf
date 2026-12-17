output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = aws_subnet.private[*].id
}

output "nat_gateway_id" {
  description = "NAT Gateway ID, or null when disabled."
  value       = try(aws_nat_gateway.this[0].id, null)
}

output "s3_endpoint_id" {
  description = "S3 Gateway Endpoint ID."
  value       = aws_vpc_endpoint.s3.id
}

output "baseline_security_group_id" {
  description = "Baseline security group ID."
  value       = aws_security_group.baseline.id
}
