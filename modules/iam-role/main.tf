# ==========================================================================
# IAM Roles
# ==========================================================================

resource "aws_iam_role" "ec2_ssm" {
  name        = "${var.project}-${var.env}-${var.iam_role_suffix}-ec2-ssm"
  description = "Allows EC2 instances to use Systems Manager."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# --------------------------------------------------------------------------

resource "aws_iam_role" "lambda_s3" {
  name        = "${var.project}-${var.env}-${var.iam_role_suffix}-lambda-s3"
  description = "Allows Lambda functions to read and write S3 objects."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_s3_execution" {
  role       = aws_iam_role.lambda_s3.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_s3_access" {
  role       = aws_iam_role.lambda_s3.name
  policy_arn = "arn:aws:iam::${var.account}:policy/${var.project}-${var.env}-${var.iam_policy_suffix}-lambda-s3-access"
}

# --------------------------------------------------------------------------

resource "aws_iam_role" "ecs_task_execution" {
  name        = "${var.project}-${var.env}-${var.iam_role_suffix}-ecs-task-execution"
  description = "Allows ECS tasks to call AWS services on your behalf."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_managed" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_secrets" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::${var.account}:policy/${var.project}-${var.env}-${var.iam_policy_suffix}-secrets-access"
}