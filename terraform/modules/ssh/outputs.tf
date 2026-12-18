output "key_pair_name" {
  description = "キーペア名"
  value       = aws_key_pair.generated_key.key_name
}

output "private_key_pem" {
  description = "秘密鍵（PEM形式）"
  value       = tls_private_key.private_key.private_key_pem
  sensitive   = true
}
