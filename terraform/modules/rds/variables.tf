variable "project" {
  description = "プロジェクト名"
  type        = string
}

variable "env" {
  description = "環境（例: dev, prod, local）"
  type        = string
}

variable "developer" {
  description = "開発者名"
  type        = string
}

variable "rds_min_acu" {
  description = "Aurora Serverless v2 の最小 ACU"
  type        = string
}

variable "rds_max_acu" {
  description = "Aurora Serverless v2 の最大 ACU"
  type        = string
}

variable "database_user" {
  description = "データベースのマスターユーザー名"
  type        = string
}

variable "database_password" {
  description = "データベースのマスターパスワード"
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPCのID"
  type        = string
}

variable "private_subnet_ids" {
  description = "RDSを配置するプライベートサブネットIDのリスト"
  type        = list(string)
}

variable "bastion_security_group_id" {
  description = "踏み台サーバのセキュリティグループID"
  type        = string
}
