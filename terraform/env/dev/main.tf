# module "s3_bucket" {
#   source  = "../../modules/s3/bucket"
#   project = local.project
#   env     = local.env
#   name    = "bucket"
# }

# module "cognito" {
#   source      = "../../modules/cognito"
#   project     = local.project
#   env = local.env
#   developer   = local.developer
# }