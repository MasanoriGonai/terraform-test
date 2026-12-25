# NLB (Network Load Balancer)
resource "aws_lb" "nlb" {
  name               = "${var.project}-${var.env}-nlb"
  internal           = true
  load_balancer_type = "network"
  subnets            = var.private_subnet_ids

  tags = {
    Name = "${var.project}-${var.env}-nlb"
  }
}

# API Gateway VPC Link
resource "aws_api_gateway_vpc_link" "vpclink" {
  name        = "${var.project}-${var.env}-vpc-link"
  target_arns = [aws_lb.nlb.arn]
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "api" {
  name = "${var.project}-${var.env}-api"
  body = templatefile("${path.module}/test_api-dev-apigateway.yml", {
    vpc_link = aws_api_gateway_vpc_link.vpclink.id
    nlb_uri  = "http://${aws_lb.nlb.dns_name}"
  })

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  lifecycle {
    ignore_changes = [
      body,
      policy
    ]
  }
}

output "api_id" {
  description = "API Gateway REST API ID"
  value       = aws_api_gateway_rest_api.api.id
}

output "nlb_dns_name" {
  description = "NLBのDNS名"
  value       = aws_lb.nlb.dns_name
}
