output "vpc_id" {
  description = "ID of the dev VPC."
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the dev public subnets."
  value       = module.networking.public_subnet_ids
}

output "app_security_group_id" {
  description = "ID of the application security group."
  value       = module.security.app_security_group_id
}

output "storage_bucket_name" {
  description = "Name of the dev S3 storage bucket."
  value       = module.storage.bucket_name
}

output "instance_id" {
  description = "ID of the application EC2 instance."
  value       = module.compute.instance_id
}

output "instance_public_ip" {
  description = "Public IPv4 address of the application EC2 instance."
  value       = module.compute.instance_public_ip
}
