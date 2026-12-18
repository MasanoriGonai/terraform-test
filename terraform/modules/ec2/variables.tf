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

variable "subnet_id" {
  description = "EC2を配置するサブネットID"
  type        = string
}

variable "security_group_id" {
  description = "EC2に適用するセキュリティグループID"
  type        = string
}

variable "key_pair_name" {
  description = "キーペア名"
  type        = string
}

variable "private_key_pem" {
  description = "秘密鍵（PEM形式）"
  type        = string
  sensitive   = true
}
