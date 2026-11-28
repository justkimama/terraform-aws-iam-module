variable "create_resources" {
  description = "Keep false for the safe default. Tests enable resources only with a mocked provider."
  type        = bool
  default     = false
  nullable    = false
}

variable "name_prefix" {
  description = "Lab resource prefix: 3-40 lowercase letters, digits, and hyphens."
  type        = string
  default     = "portfolio-lab"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,38}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3-40 lowercase characters, start with a letter, and end with a letter or digit."
  }
}

variable "bucket_name" {
  description = "Hypothetical existing standard S3 bucket; this lab never creates a bucket."
  type        = string
  default     = "portfolio-lab-example"
  nullable    = false

  validation {
    condition = (
      can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.bucket_name)) &&
      !startswith(var.bucket_name, "xn--") &&
      !startswith(var.bucket_name, "sthree-") &&
      !startswith(var.bucket_name, "amzn-s3-demo-") &&
      !endswith(var.bucket_name, "-s3alias") &&
      !endswith(var.bucket_name, "--ol-s3") &&
      !endswith(var.bucket_name, "--x-s3") &&
      !endswith(var.bucket_name, "--table-s3")
    )
    error_message = "Use a 3-63 character lowercase bucket name without dots, wildcards, or reserved S3 names."
  }
}

variable "object_prefix" {
  description = "Nonempty S3 path ending in /; wildcards and IAM policy variables are forbidden."
  type        = string
  default     = "reports/"
  nullable    = false

  validation {
    condition     = length(var.object_prefix) <= 256 && can(regex("^([A-Za-z0-9_-][A-Za-z0-9._-]*/)+$", var.object_prefix))
    error_message = "Use a nonempty path of plain letters, digits, _, -, or . inside segments, ending in / (max 256 characters)."
  }
}

variable "account_id" {
  description = "Fictional account ID used to render log ARNs offline; not obtained from AWS."
  type        = string
  default     = "123456789012"
  nullable    = false

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "The account ID must contain exactly 12 digits."
  }
}

variable "region" {
  description = "AWS commercial region used to render this lab's ARNs."
  type        = string
  default     = "ap-northeast-2"
  nullable    = false

  validation {
    condition     = can(regex("^(af|ap|ca|eu|il|me|mx|sa|us)-(central|east|north|northeast|northwest|south|southeast|southwest|west)-[0-9]+$", var.region))
    error_message = "Use an AWS commercial region name; GovCloud and China partitions are outside this lab."
  }
}

variable "log_retention_days" {
  description = "Bounded log retention; indefinite retention is intentionally unavailable."
  type        = number
  default     = 14
  nullable    = false

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30], var.log_retention_days)
    error_message = "Choose 1, 3, 5, 7, 14, or 30 days of retention."
  }
}

variable "permissions_boundary_arn" {
  description = "Optional account-scoped IAM managed-policy boundary; no policy is created for it."
  type        = string
  default     = null

  validation {
    condition     = var.permissions_boundary_arn == null ? true : can(regex("^arn:aws:iam::[0-9]{12}:policy/[A-Za-z0-9_+=,.@/-]+$", var.permissions_boundary_arn))
    error_message = "Provide an account-scoped IAM policy ARN without wildcards, or null."
  }
}
