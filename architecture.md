# アーキテクチャ図

## AWS インフラ構成

```mermaid
graph TB
    Internet((インターネット))
    User(["ユーザー"])
    Developer(["開発者"])

    subgraph AWS["AWS (ap-northeast-1)"]

        subgraph Cognito["Cognito"]
            UP["User Pool\nMFA(TOTP/SMS)有効\nメール・電話番号認証"]
        end

        subgraph VPC["VPC 10.0.0.0/16"]
            IGW["Internet Gateway"]

            subgraph PublicSubnets["パブリックサブネット"]
                PUB1A["public_1a\n10.0.1.0/24\nap-northeast-1a"]
                PUB1B["public_1b\n10.0.2.0/24\nap-northeast-1c"]
                PUB1C["public_1c\n10.0.3.0/24\nap-northeast-1d"]

                subgraph BastionSG["Security Group: bastion-sg\nIngress: 22/tcp 0.0.0.0/0"]
                    BASTION["踏み台サーバ\nAmazon Linux 2023\nt2.micro\nEBS: 8GB gp3"]
                end

                subgraph EC2SG["Security Group: ec2-sg\nIngress: 22/tcp, 80/tcp"]
                    EC2["EC2 Instance\nAmazon Linux 2023\nt2.micro\nEBS: 20GB gp3"]
                    DOCKER["Docker\nnginx:latest\n:80"]
                end
            end

            subgraph PrivateSubnets["プライベートサブネット"]
                PRI1A["private_1a\n10.0.10.0/24\nap-northeast-1a"]
                PRI1B["private_1b\n10.0.20.0/24\nap-northeast-1d"]
                PRI1C["private_1c\n10.0.30.0/24\nap-northeast-1c"]

                subgraph RDSSG["Security Group: rds-sg\nIngress: 3306/tcp from bastion-sg"]
                    RDSC["RDS Cluster\nAurora MySQL 8.0\nServerless v2\nACU: 8〜8"]
                    RDSI["RDS Cluster Instance\ndb.serverless\nTZ: Asia/Tokyo"]
                end
            end

            RT["Route Table\n0.0.0.0/0 → IGW"]
        end

        subgraph Serverless["サーバーレス"]
            LAMBDA["Lambda\ntest_terraform\nPython 3.9"]
            LAMBDA_ROLE["IAM Role\nlambda-exec-role\nCloudWatch Logs権限"]
        end

        subgraph Storage["ストレージ"]
            S3["S3 Bucket\n{project}-{env}-bucket"]
        end

        CW["CloudWatch Logs"]
        SNS["SNS\nSMS送信"]
        KeyPair["Key Pair\nmy-terraform-ec2-key\nRSA 4096bit"]
    end

    User -->|"認証"| UP
    UP -->|"SMS MFA"| SNS
    Internet -->|"HTTP :80"| IGW
    Internet -->|"SSH :22"| IGW
    IGW --> RT
    RT --> PUB1A
    PUB1A --> EC2
    EC2 --> DOCKER
    KeyPair -->|"SSH接続"| EC2
    Developer -->|"SSH :22"| BASTION
    BASTION -->|"MySQL :3306"| RDSC
    RDSC --> RDSI
    LAMBDA --> LAMBDA_ROLE
    LAMBDA_ROLE -->|"ログ出力"| CW
    LAMBDA --> S3
```

## ポート設定

| ポート | プロトコル | 方向 | 対象SG | 送信元 | 用途 |
|--------|-----------|------|--------|--------|------|
| 22 | TCP | Inbound | ec2-sg | 0.0.0.0/0 | SSH接続 |
| 80 | TCP | Inbound | ec2-sg | 0.0.0.0/0 | HTTP (nginx) |
| 22 | TCP | Inbound | bastion-sg | 0.0.0.0/0 | SSH接続 |
| 3306 | TCP | Inbound | rds-sg | bastion-sg | Aurora MySQL（踏み台経由） |
| 全ポート | 全プロトコル | Outbound | 全SG | - | インターネットアクセス |

## RDS接続手順

```
開発者
  └─ SSH → 踏み台サーバ (public_1a / パブリックIP)
              └─ MySQL :3306 → RDS Cluster (private subnet)
```

```bash
# 踏み台にSSH接続
ssh -i <秘密鍵> ec2-user@<bastion_public_ip>

# 踏み台からRDSに接続
mysql -h <rds_endpoint> -u postgress -p
```

## モジュール構成

```mermaid
graph LR
    subgraph env["terraform/env/dev"]
        MAIN["main.tf"]
    end

    subgraph modules["terraform/modules"]
        VPC["vpc\n・VPC\n・Subnet x6\n・Internet Gateway\n・Route Table\n・Security Group (EC2)"]
        SSH["ssh\n・TLS Private Key\n・Key Pair"]
        BASTION["bastion\n・EC2 Instance\n・Security Group\n・パブリックIP"]
        EC2["ec2\n・EC2 Instance\n・nginx (Docker)"]
        RDS["rds\n・RDS Cluster (Aurora MySQL)\n・RDS Cluster Instance\n・Subnet Group\n・Security Group\n・Parameter Group"]
        COG["cognito\n・User Pool\n・MFA (TOTP/SMS)\n・IAM Role for SNS"]
        LAM["lambda\n・Lambda Function\n・IAM Role\n・IAM Policy"]
        S3M["s3/bucket\n・S3 Bucket"]
    end

    MAIN -->|"project, env, developer"| VPC
    MAIN -->|"project, env, developer"| SSH
    MAIN -->|"vpc_id\npublic_subnet_id\nkey_pair_name"| BASTION
    MAIN -->|"subnet_id\nsecurity_group_id\nkey_pair_name\nprivate_key_pem"| EC2
    MAIN -->|"vpc_id\nprivate_subnet_ids\nbastion_security_group_id\nrds_min/max_acu\ndatabase_user/password"| RDS
    MAIN -->|"project, env, developer"| COG
    MAIN -->|"project, env, developer"| LAM
    MAIN -->|"project, env, name"| S3M

    VPC -->|"vpc_id\npublic_subnet_1a_id\nec2_security_group_id\nprivate_subnet_ids"| MAIN
    SSH -->|"key_pair_name\nprivate_key_pem"| MAIN
    BASTION -->|"bastion_security_group_id\nbastion_public_ip"| MAIN
```

## CI/CD フロー

```mermaid
flowchart TD
    DEV["開発者"] -->|"git push"| GH["GitHub\nmain ブランチ"]

    GH -->|"terraform/** 変更検知"| GA["GitHub Actions"]

    subgraph GA["GitHub Actions"]
        direction TB
        CHECKOUT["Checkout"]
        OIDC["Configure AWS Credentials\nOIDC認証"]
        INIT["terraform init\nS3 Backend"]
        FMT["terraform fmt"]
        VALIDATE["terraform validate"]
        PLAN["terraform plan"]
        APPLY["terraform apply"]

        CHECKOUT --> OIDC --> INIT --> FMT --> VALIDATE --> PLAN --> APPLY
    end

    subgraph AWS_DEV["AWS (dev)"]
        S3_DEV["S3\ndev/terraform.tfstate"]
        INFRA_DEV["インフラリソース\nVPC / EC2 / 踏み台\nRDS / Cognito / Lambda / S3"]
    end

    subgraph AWS_PROD["AWS (prod)"]
        S3_PROD["S3\nprod/terraform.tfstate"]
        INFRA_PROD["インフラリソース\nVPC / EC2 / 踏み台\nRDS / Cognito / Lambda / S3"]
    end

    GA -->|"dev環境"| AWS_DEV
    GA -->|"prod環境"| AWS_PROD
```
