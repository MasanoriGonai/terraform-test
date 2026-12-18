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

# module "vpc" {
#   source    = "../../modules/vpc"
#   project   = local.project
#   env       = local.env
#   developer = local.developer
# }

# module "ssh" {
#   source    = "../../modules/ssh"
#   project   = local.project
#   env       = local.env
#   developer = local.developer
# }

# module "ec2" {
#   source            = "../../modules/ec2"
#   project           = local.project
#   env               = local.env
#   developer         = local.developer
#   subnet_id         = module.vpc.public_subnet_1a_id
#   security_group_id = module.vpc.ec2_security_group_id
#   key_pair_name     = module.ssh.key_pair_name
#   private_key_pem   = module.ssh.private_key_pem
# }