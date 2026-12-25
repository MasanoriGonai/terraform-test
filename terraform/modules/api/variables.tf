variable "project" {
  type        = string
  description = "プロジェクト名"
}

variable "env" {
  type        = string
  description = "環境（例: dev, prod, local）"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "NLBを配置するプライベートサブネットIDのリスト"
}
