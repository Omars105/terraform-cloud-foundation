output "instance_role_arn" {
  description = "ARN of the application IAM role."
  value       = aws_iam_role.app_instance.arn
}

output "instance_profile_name" {
  description = "Name of the IAM instance profile."
  value       = aws_iam_instance_profile.app_instance.name
}
