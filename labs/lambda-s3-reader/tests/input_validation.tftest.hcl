mock_provider "aws" {}

run "reject_empty_prefix" {
  command = plan
  variables { object_prefix = "" }
  expect_failures = [var.object_prefix]
}

run "reject_wildcard_prefix" {
  command = plan
  variables { object_prefix = "reports*/" }
  expect_failures = [var.object_prefix]
}

run "reject_question_mark_prefix" {
  command = plan
  variables { object_prefix = "reports?/" }
  expect_failures = [var.object_prefix]
}

run "reject_traversal_prefix" {
  command = plan
  variables { object_prefix = "reports/../" }
  expect_failures = [var.object_prefix]
}

run "reject_policy_variable_prefix" {
  command = plan
  variables { object_prefix = "$${aws:username}/" }
  expect_failures = [var.object_prefix]
}

run "reject_prefix_without_directory_boundary" {
  command = plan
  variables { object_prefix = "reports" }
  expect_failures = [var.object_prefix]
}

run "reject_wildcard_bucket" {
  command = plan
  variables { bucket_name = "iam-study-*" }
  expect_failures = [var.bucket_name]
}

run "reject_reserved_bucket_suffix" {
  command = plan
  variables { bucket_name = "iam-study--x-s3" }
  expect_failures = [var.bucket_name]
}

run "reject_indefinite_log_retention" {
  command = plan
  variables { log_retention_days = 0 }
  expect_failures = [var.log_retention_days]
}

run "reject_invalid_resource_name" {
  command = plan
  variables { name_prefix = "Wrong_Name" }
  expect_failures = [var.name_prefix]
}

run "reject_malformed_account_id" {
  command = plan
  variables { account_id = "1234*" }
  expect_failures = [var.account_id]
}

run "reject_wildcard_boundary" {
  command = plan
  variables { permissions_boundary_arn = "arn:aws:iam::123456789012:policy/*" }
  expect_failures = [var.permissions_boundary_arn]
}

run "reject_unsupported_partition_region" {
  command = plan
  variables { region = "cn-north-1" }
  expect_failures = [var.region]
}
