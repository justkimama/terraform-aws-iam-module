# ==========================================================================
# IAM Policies
# ==========================================================================

resource "aws_iam_policy" "ec2_ssm_access" {
  name = "${var.project}-${var.env}-${var.iam_policy_suffix}-ec2-ssm-access"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "SSMAccess"
      Effect = "Allow"
      Action = [
        "ssm:GetParameter",
        "ssm:GetParameters",
        "ssm:GetParametersByPath",
        "ssm:DescribeParameters"
      ]
      Resource = ["*"]
    }]
  })
}

resource "aws_iam_policy" "lambda_to_s3_access" {
  name = "${var.project}-${var.env}-${var.iam_policy_suffix}-lambda-to-s3-access"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "S3Access"
      Effect = "Allow"
      Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"]
      Resource = []
    }]
  })
}

resource "aws_iam_policy" "lambda_to_secretsmanager_access" {
  name = "${var.project}-${var.env}-${var.iam_policy_suffix}-lambda-to-secretsmanager-access"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "SecretsAccess"
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = ""
    }]
  })
}

resource "aws_iam_policy" "ecs_to_cloudwatch_access" {
  name = "${var.project}-${var.env}-${var.iam_policy_suffix}-ecs-to-cloudwatch-access"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "CloudWatchAccess"
      Effect = "Allow"
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogStreams",
        "cloudwatch:PutMetricData"
      ]
      Resource = ["arn:aws:logs:*:*:*"]
    }]
  })
}

resource "aws_iam_policy" "ecs_to_s3_access" {
  name = "${var.project}-${var.env}-${var.iam_policy_suffix}-ecs-to-s3-access"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "S3Access"
      Effect = "Allow"
      Action = ["s3:GetObject", "s3:PutObject", "s3:ListBucket", "s3:DeleteObject"]
      Resource = []
    }]
  })
}