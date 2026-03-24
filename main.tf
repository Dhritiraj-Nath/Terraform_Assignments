# 🔹 1. Provider (Core)
# =========================
provider "aws" {
  version = "~> 6.0"
  region  = var.region
}

# 🔹 2. Networking (Default VPC)
# =========================
resource "aws_default_vpc" "Dhritiraj" {
  tags = {
    Name = "Default VPC"
  }
}

# 🔹 3. Data Sources
# =========================
data "http" "my_ip" {
  url = "https://checkip.amazonaws.com/"
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [aws_default_vpc.Dhritiraj.id]
  }
}

# 🔹 4. Security Groups
# =========================

# EC2 Security Group
resource "aws_security_group" "allow_tls" {
  name        = "My-SG"
  description = "Allow HTTP from my IP and all outbound"
  vpc_id      = aws_default_vpc.Dhritiraj.id
}

resource "aws_vpc_security_group_ingress_rule" "allow_http_my_ip" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "${chomp(data.http.my_ip.response_body)}/32"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_out" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# ALB Security Group
resource "aws_security_group" "alb_sg" {
  name   = "alb-sg"
  vpc_id = aws_default_vpc.Dhritiraj.id
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_out" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# 🔹 5. EC2 Instance (Compute)
# =========================
resource "aws_instance" "test" {
  ami           = var.ami_id
  instance_type = var.instance_type

  vpc_security_group_ids = [aws_security_group.allow_tls.id]

  tags = {
    Name = "HelloWorld"
  }
}

# Elastic IP
resource "aws_eip" "eip" {
  instance = aws_instance.test.id
}

# 🔹 6. Load Balancer
# =========================

# ALB
resource "aws_lb" "alb" {
  name               = var.alb_name
  load_balancer_type = "application"
  subnets            = data.aws_subnets.default.ids
  security_groups    = [aws_security_group.alb_sg.id]
}

# Target Group
resource "aws_lb_target_group" "tg" {
  name     = var.target_group_name
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_default_vpc.Dhritiraj.id
}

# Attach EC2 to Target Group
resource "aws_lb_target_group_attachment" "attach" {
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.test.id
  port             = 80
}

# Listener
resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}
