output "public_subnet_1a_id" {
  description = "パブリックサブネット1aのID"
  value       = aws_subnet.public_1a.id
}

output "ec2_security_group_id" {
  description = "EC2セキュリティグループのID"
  value       = aws_security_group.ec2-sg.id
}

output "vpc_id" {
  description = "VPCのID"
  value       = aws_vpc.my-ec2-vpc.id
}

output "private_subnet_ids" {
  description = "プライベートサブネットIDのリスト"
  value       = [
    aws_subnet.private_1a.id,
    aws_subnet.private_1b.id,
    aws_subnet.private_1c.id,
  ]
}
