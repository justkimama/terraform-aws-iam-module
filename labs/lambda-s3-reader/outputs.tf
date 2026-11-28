output "trust_policy_json" {
  description = "Rendered trust policy, inspectable even when resource creation is disabled."
  value       = jsonencode(local.trust_policy)
}

output "access_policy_json" {
  description = "Rendered policy for assertions and design review; no live IAM evaluation is implied."
  value       = jsonencode(local.access_policy)
}

output "role_arn" {
  description = "Null by default; available only when resources are enabled."
  value       = try(aws_iam_role.reader[0].arn, null)
}

output "log_group_name" {
  description = "Null by default; this lab does not create a Lambda function."
  value       = try(aws_cloudwatch_log_group.reader[0].name, null)
}
