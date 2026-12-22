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

variable "vpc_id" {
  description = "VPCのID"
  type        = string
}

variable "public_subnet_id" {
  description = "踏み台サーバを配置するパブリックサブネットID"
  type        = string
}

variable "key_pair_name" {
  description = "キーペア名"
  type        = string
}
