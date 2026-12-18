output "public_subnet_1a_id" {
  description = "パブリックサブネット1aのID"
  value       = aws_subnet.public_1a.id
}

output "ec2_security_group_id" {
  description = "EC2セキュリティグループのID"
  value       = aws_security_group.ec2-sg.id
}
