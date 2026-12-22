# VPC
resource "aws_vpc" "my-ec2-vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "my-ec2-vpc"
  }
}

# Public Subnet: public_1a, public_1b, public_1c
resource "aws_subnet" "public_1a" {
  vpc_id = aws_vpc.my-ec2-vpc.id

  availability_zone       = "ap-northeast-1a"
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = "true"

  tags = {
    Name = "my-ec2-vpc-public-1a"
  }
}

resource "aws_subnet" "public_1b" {
  vpc_id = aws_vpc.my-ec2-vpc.id

  availability_zone       = "ap-northeast-1c"
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = "true"

  tags = {
    Name = "my-ec2-vpc-public-1b"
  }
}

resource "aws_subnet" "public_1c" {
  vpc_id = aws_vpc.my-ec2-vpc.id

  availability_zone       = "ap-northeast-1d"
  cidr_block              = "10.0.3.0/24"
  map_public_ip_on_launch = "true"

  tags = {
    Name = "my-ec2-vpc-public-1c"
  }
}


# Private Subnets: private_1a, private_1b, private_1c
resource "aws_subnet" "private_1a" {
  vpc_id = aws_vpc.my-ec2-vpc.id

  availability_zone = "ap-northeast-1a"
  cidr_block        = "10.0.10.0/24"

  tags = {
    Name = "my-ec2-vpc-private-1a"
  }
}

resource "aws_subnet" "private_1b" {
  vpc_id = aws_vpc.my-ec2-vpc.id

  availability_zone = "ap-northeast-1d"
  cidr_block        = "10.0.20.0/24"

  tags = {
    Name = "my-ec2-vpc-private-1b"
  }
}

resource "aws_subnet" "private_1c" {
  vpc_id = aws_vpc.my-ec2-vpc.id

  availability_zone = "ap-northeast-1c"
  cidr_block        = "10.0.30.0/24"

  tags = {
    Name = "my-ec2-vpc-private-1c"
  }
}


# Internet Gateway
resource "aws_internet_gateway" "my-ec2-vpc-igw" {
  vpc_id = aws_vpc.my-ec2-vpc.id

  tags = {
    Name = "my-ec2-vpc-igw"
  }
}

# Route table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.my-ec2-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my-ec2-vpc-igw.id
  }
  tags = {
    Name = "my-ec2-vpc-pulic-rt"
  }
}

# Subnetルートテーブルとの関連付け
resource "aws_route_table_association" "public_rt_1a" {
  subnet_id      = aws_subnet.public_1a.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_rt_1b" {
  subnet_id      = aws_subnet.public_1b.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_rt_1c" {
  subnet_id      = aws_subnet.public_1c.id
  route_table_id = aws_route_table.public_rt.id
}

# Security Group (EC2)
resource "aws_security_group" "ec2-sg" {
  name        = "allow-ssh-http"
  description = "Allow ssh and http"
  vpc_id      = aws_vpc.my-ec2-vpc.id

  tags = {
    Name = "ec2-sg"
  }
}

# インターネットから22番ポートへアクセスを許可
resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.ec2-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

# インターネットから80番ポートへアクセスを許可
resource "aws_vpc_security_group_ingress_rule" "allow_http_ipv4" {
  security_group_id = aws_security_group.ec2-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

# VPCからインターネットにアクセスを許可
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.ec2-sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # 全てのポート
}
