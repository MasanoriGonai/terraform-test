terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }

  # S3バックエンド設定
  # バケット名はGitHub Actionsの `terraform init` 時に -backend-config で渡す
  backend "s3" {}
}
