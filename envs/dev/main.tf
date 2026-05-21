module "iam_policy" {
  source       = "../../modules/iam-policy"
  env                        = var.env
  account                    = var.account
}

module "iam_role" {
  source = "../../modules/iam-role"
  env       = var.env
  account   = var.account
}
