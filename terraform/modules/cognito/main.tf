data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "random_id" "external_id" {
  byte_length = 16
}

# MFAを有効にしたCognito User Poolを作成する
resource "aws_cognito_user_pool" "main" {
  name = "${var.project}-${var.env}-user-pool"

  admin_create_user_config {
    allow_admin_create_user_only = true
  }

  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_numbers   = true
    require_symbols   = true
    require_uppercase = true
  }

  auto_verified_attributes = ["email", "phone_number"]

  mfa_configuration = "ON"
  software_token_mfa_configuration {
    enabled = true
  }

  # SMS設定  
  sms_configuration {
    external_id    = random_id.external_id.hex
    sns_caller_arn = aws_iam_role.cognito_sns.arn
    sns_region     = data.aws_region.current.region
  }

  # SMS認証に必要な電話番号属性
  schema {
    attribute_data_type = "String"
    name                = "phone_number"
    required            = true
    mutable             = true
  }
}

# SMS MFA用のIAMロール
resource "aws_iam_role" "cognito_sns" {
  name = "${var.project}-${var.env}-cognito-sns-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cognito-idp.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId"    = random_id.external_id.hex
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnLike = {
            "aws:SourceArn" = "arn:aws:cognito-idp:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:userpool/*"
          }
        }
      }
    ]
  })
}

# IAMポリシーを作成し、Cognito User PoolがSNSにアクセスできるようにする
resource "aws_iam_role_policy" "cognito_sns" {
  name = "${var.project}-${var.env}-cognito-sns-policy"
  role = aws_iam_role.cognito_sns.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = "*"
      }
    ]
  })
}
