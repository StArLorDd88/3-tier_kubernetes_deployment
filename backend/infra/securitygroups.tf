data "aws_ip_ranges" "cloudfront" {
  services = ["CLOUDFRONT"]
  regions  = ["GLOBAL"]
}

locals {
  cloudfront_cidrs_chunks = chunklist(data.aws_ip_ranges.cloudfront.cidr_blocks, 60)
}

# Create multiple ALB security groups dynamically
resource "aws_security_group" "alb_sg" {
  for_each = { for idx, cidrs in local.cloudfront_cidrs_chunks : idx => cidrs }

  name   = "alb-sg-${each.key}"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = each.value
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Backend Security Group
resource "aws_security_group" "backend_sg_private" {
  name   = "backend-sg-private"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [for sg in aws_security_group.alb_sg : sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}