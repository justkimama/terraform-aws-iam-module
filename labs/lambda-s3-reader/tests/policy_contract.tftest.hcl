# Every run is a plan against a mock: no provider can create cloud resources.
mock_provider "aws" {}

run "safe_defaults_create_nothing" {
  command = plan

  assert {
    condition = (
      length(aws_iam_role.reader) == 0 &&
      length(aws_iam_role_policy.reader) == 0 &&
      length(aws_cloudwatch_log_group.reader) == 0 &&
      output.role_arn == null && output.log_group_name == null
    )
    error_message = "The default configuration must not propose any managed resources."
  }

  assert {
    condition     = jsondecode(output.access_policy_json).Version == "2012-10-17"
    error_message = "The disabled lab must still expose reviewable policy JSON."
  }
}

run "enabled_role_is_lambda_only_and_policy_is_prefix_scoped" {
  command = plan

  variables {
    create_resources = true
  }

  assert {
    condition = (
      length(aws_iam_role.reader) == 1 &&
      length(aws_iam_role_policy.reader) == 1 &&
      length(aws_cloudwatch_log_group.reader) == 1 &&
      aws_iam_role_policy.reader[0].role == aws_iam_role.reader[0].name &&
      aws_iam_role.reader[0].name == "portfolio-lab-reader" &&
      aws_iam_role.reader[0].max_session_duration == 3600
    )
    error_message = "Enabling the mock must create exactly one role, its attached inline policy, and one log group."
  }

  assert {
    condition = jsondecode(aws_iam_role.reader[0].assume_role_policy) == jsondecode(jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Sid       = "LambdaServiceOnly"
        Effect    = "Allow"
        Action    = ["sts:AssumeRole"]
        Principal = { Service = "lambda.amazonaws.com" }
      }]
    }))
    error_message = "Only the Lambda service may assume this execution role; no user, account root, or wildcard principal is permitted."
  }

  assert {
    condition = jsondecode(aws_iam_role_policy.reader[0].policy) == jsondecode(jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Sid      = "ListSelectedPrefix"
          Effect   = "Allow"
          Action   = ["s3:ListBucket"]
          Resource = ["arn:aws:s3:::portfolio-lab-example"]
          Condition = {
            StringLike = { "s3:prefix" = ["reports/*"] }
          }
        },
        {
          Sid      = "ReadSelectedObjects"
          Effect   = "Allow"
          Action   = ["s3:GetObject"]
          Resource = ["arn:aws:s3:::portfolio-lab-example/reports/*"]
        },
        {
          Sid      = "WriteExistingLogGroupStreams"
          Effect   = "Allow"
          Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
          Resource = ["arn:aws:logs:ap-northeast-2:123456789012:log-group:/aws/lambda/portfolio-lab-reader:log-stream:*"]
        }
      ]
    }))
    error_message = "The policy contract allows only prefix-scoped S3 listing/reading and this function's log streams, with no write/delete, wildcard resource, KMS, or CreateLogGroup permission."
  }

  assert {
    condition = (
      aws_cloudwatch_log_group.reader[0].name == "/aws/lambda/portfolio-lab-reader" &&
      aws_cloudwatch_log_group.reader[0].retention_in_days == 14 &&
      aws_iam_role.reader[0].tags["Purpose"] == "AI-assisted-personal-lab"
    )
    error_message = "The dedicated log group needs bounded retention and explicit personal-lab identification."
  }
}

run "custom_inputs_propagate_without_broadening_access" {
  command = plan

  variables {
    create_resources         = true
    name_prefix              = "test-audit"
    bucket_name              = "test-audit-artifacts"
    object_prefix            = "team-a/quarter_1/"
    account_id               = "111122223333"
    region                   = "us-east-1"
    log_retention_days       = 7
    permissions_boundary_arn = "arn:aws:iam::111122223333:policy/lab/ReadOnlyBoundary"
  }

  assert {
    condition = (
      aws_iam_role.reader[0].name == "test-audit-reader" &&
      aws_iam_role.reader[0].permissions_boundary == "arn:aws:iam::111122223333:policy/lab/ReadOnlyBoundary" &&
      aws_iam_role_policy.reader[0].role == "test-audit-reader" &&
      output.log_group_name == "/aws/lambda/test-audit-reader" &&
      aws_cloudwatch_log_group.reader[0].retention_in_days == 7
    )
    error_message = "Custom identity, permissions boundary, log group, and retention must reach the planned resources."
  }

  assert {
    condition = (
      jsondecode(output.access_policy_json).Statement[0].Resource[0] == "arn:aws:s3:::test-audit-artifacts" &&
      jsondecode(output.access_policy_json).Statement[0].Condition.StringLike["s3:prefix"][0] == "team-a/quarter_1/*" &&
      jsondecode(output.access_policy_json).Statement[1].Resource[0] == "arn:aws:s3:::test-audit-artifacts/team-a/quarter_1/*" &&
      jsondecode(output.access_policy_json).Statement[2].Resource[0] == "arn:aws:logs:us-east-1:111122223333:log-group:/aws/lambda/test-audit-reader:log-stream:*"
    )
    error_message = "A nested prefix and alternate region/account must remain scoped to their exact intended resources."
  }
}
