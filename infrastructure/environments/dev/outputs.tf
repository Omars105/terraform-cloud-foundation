output "vpc_id" {
  description = "ID of the dev VPC."
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the dev public subnets."
  value       = module.networking.public_subnet_ids
}

output "instance_id" {
  description = "ID of the application EC2 instance."
  value       = module.compute.instance_id
}

output "instance_public_ip" {
  description = "Public IP address of the application EC2 instance."
  value       = module.compute.public_ip
}

output "artifacts_bucket_name" {
  description = "Name of the dev artifacts S3 bucket."
  value       = module.storage.bucket_id
}
