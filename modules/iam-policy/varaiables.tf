variable "env" {
  description = "Environment name"
  type        = string
}

variable "project" {
  description = "Project prefix"
  type        = string
  default     = "pj"
}

variable "account" {
  description = "AWS Account ID"
  type        = string
}

variable "iam_role_suffix" {
  description = "Suffix for IAM Role"
  type        = string
  default     = "iamrole"
}

variable "iam_policy_suffix" {
  description = "Suffix for IAM Policy"
  type        = string
  default     = "iampolicy"
}

variable "aurora_db_suffix" {
  description = "Suffix for Aurora DB"
  type        = string
}