# 踏み台サーバ用セキュリティグループ
resource "aws_security_group" "bastion-sg" {
  name        = "${var.project}-${var.env}-bastion-sg"
  description = "Security group for bastion server"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project}-${var.env}-bastion-sg"
  }
}

# インターネットからSSHを許可
resource "aws_vpc_security_group_ingress_rule" "bastion_ssh" {
  security_group_id = aws_security_group.bastion-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

# アウトバウンド全許可
resource "aws_vpc_security_group_egress_rule" "bastion_egress" {
  security_group_id = aws_security_group.bastion-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# 踏み台サーバ
resource "aws_instance" "bastion" {
  ami                         = "ami-08ce76bae392de7dc" # Amazon Linux 2023
  instance_type               = "t2.micro"
  subnet_id                   = var.public_subnet_id
  key_name                    = var.key_pair_name
  vpc_security_group_ids      = [aws_security_group.bastion-sg.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "${var.project}-${var.env}-bastion"
  }
}

output "bastion_public_ip" {
  description = "踏み台サーバのパブリックIP"
  value       = aws_instance.bastion.public_ip
}

output "bastion_security_group_id" {
  description = "踏み台サーバのセキュリティグループID"
  value       = aws_security_group.bastion-sg.id
}
