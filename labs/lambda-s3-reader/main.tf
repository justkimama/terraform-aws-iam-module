# Clean-room AI-assisted portfolio lab. No code from the legacy modules is used.
locals {
  function_name = "${var.name_prefix}-reader"
  bucket_arn    = "arn:aws:s3:::${var.bucket_name}"
  log_group     = "/aws/lambda/${local.function_name}"
  log_streams   = "arn:aws:logs:${var.region}:${var.account_id}:log-group:${local.log_group}:log-stream:*"

  tags = {
    Project   = "lambda-s3-reader-lab"
    Purpose   = "AI-assisted-personal-lab"
    ManagedBy = "Terraform"
  }

  trust_policy = {
    Version = "2012-10-17"
    Statement = [{
      Sid       = "LambdaServiceOnly"
      Effect    = "Allow"
      Action    = ["sts:AssumeRole"]
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  }

  access_policy = {
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListSelectedPrefix"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = [local.bucket_arn]
        Condition = {
          StringLike = { "s3:prefix" = ["${var.object_prefix}*"] }
        }
      },
      {
        Sid      = "ReadSelectedObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = ["${local.bucket_arn}/${var.object_prefix}*"]
      },
      {
        Sid      = "WriteExistingLogGroupStreams"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = [local.log_streams]
      }
    ]
  }
}

resource "aws_iam_role" "reader" {
  count = var.create_resources ? 1 : 0

  name                 = local.function_name
  description          = "AI-assisted lab: Lambda reads one S3 prefix."
  assume_role_policy   = jsonencode(local.trust_policy)
  max_session_duration = 3600
  permissions_boundary = var.permissions_boundary_arn
  tags                 = local.tags
}

resource "aws_iam_role_policy" "reader" {
  count = var.create_resources ? 1 : 0

  name   = "${var.name_prefix}-read-selected-prefix"
  role   = aws_iam_role.reader[0].name
  policy = jsonencode(local.access_policy)
}

# Created by the infrastructure owner, so the execution role needs no CreateLogGroup.
resource "aws_cloudwatch_log_group" "reader" {
  count = var.create_resources ? 1 : 0

  name              = local.log_group
  retention_in_days = var.log_retention_days
  tags              = local.tags
}
