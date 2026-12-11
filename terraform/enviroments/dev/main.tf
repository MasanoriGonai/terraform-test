module "s3_bucket" {
  source = "../../modules/s3/bucket"
  project = local.project
  env     = local.env
  name    = "bucket"
}
