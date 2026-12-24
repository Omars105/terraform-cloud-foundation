output "instance_id" {
  description = "ID of the EC2 instance."
  value       = aws_instance.app.id
}

output "instance_public_ip" {
  description = "Public IPv4 address of the EC2 instance."
  value       = aws_instance.app.public_ip
}

output "instance_private_ip" {
  description = "Private IPv4 address of the EC2 instance."
  value       = aws_instance.app.private_ip
}

output "ami_id" {
  description = "AMI ID used for the EC2 instance."
  value       = data.aws_ami.ubuntu.id
}
