# RDSサブネットグループ
resource "aws_db_subnet_group" "ecs-rds-subnet-group" {
  name       = "${var.project}-${var.env}-rds-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "${var.project}-${var.env}-rds-subnet-group"
  }
}

# RDS用セキュリティグループ
resource "aws_security_group" "ecs-sg-rds" {
  name        = "${var.project}-${var.env}-rds-sg"
  description = "Security group for RDS"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    cidr_blocks     = ["10.0.0.0/16"]
    description     = "From VPC"
  }

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.bastion_security_group_id]
    description     = "From Bastion"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project}-${var.env}-rds-sg"
  }
}

# RDS Cluster
resource "aws_rds_cluster" "ecs-rds-cluster" {
  # クラスター名
  cluster_identifier = "${var.project}-database-cluster"

  # RDSサブネットグループ
  db_subnet_group_name   = aws_db_subnet_group.ecs-rds-subnet-group.name
  vpc_security_group_ids = [aws_security_group.ecs-sg-rds.id]

  # データベースエンジン
  engine         = "aurora-mysql"
  engine_version = "8.0.mysql_aurora.3.05.2"
  port           = "3306"

  # データベースアクセス情報（variable.tfで指定）
  master_username = var.database_user
  master_password = var.database_password

  # RDS削除時のスナップショット有効/無効
  skip_final_snapshot = true

  # Aurora ACU設定
  serverlessv2_scaling_configuration {
    min_capacity = var.rds_min_acu
    max_capacity = var.rds_max_acu
  }

  # RDSパラメータグループ設定（別で定義）
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.ecs-rds-parameter.name
}

# RDS Cluster Instance
resource "aws_rds_cluster_instance" "ecs-rds-cluster-instance" {
  # インスタンス名
  identifier = "${var.project}-database-cluster-instance"

  # RDSクラスター
  cluster_identifier = aws_rds_cluster.ecs-rds-cluster.id

  # データベースエンジン
  engine         = aws_rds_cluster.ecs-rds-cluster.engine
  engine_version = aws_rds_cluster.ecs-rds-cluster.engine_version

  # インスタンス設定（今回はServerless.V2）
  instance_class = "db.serverless"

  # RDSサブネットグループ
  db_subnet_group_name = aws_db_subnet_group.ecs-rds-subnet-group.name
}

# RDSパラメータグループ
resource "aws_rds_cluster_parameter_group" "ecs-rds-parameter" {
  name   = "${var.project}-database-cluster-parameter-group"
  family = "aurora-mysql8.0"

  parameter {
    name  = "time_zone"
    value = "Asia/Tokyo"
  }
}
