terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      ManagedBy   = "terraform"
      Project     = var.project_name
      Environment = var.environment
    }
  }
}

# ─── Locals ───────────────────────────────────────────────────────────────────

locals {
  name_prefix   = "${var.project_name}-${var.environment}"
  is_production = var.environment == "prod"

  common_tags = merge(var.tags, {
    Name = local.name_prefix
  })
}

# ─── Data Sources ─────────────────────────────────────────────────────────────

data "aws_caller_identity" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_vpc" "default" {
  default = true
}

# ─── Security Group ───────────────────────────────────────────────────────────

resource "aws_security_group" "web" {
  name        = "${local.name_prefix}-sg"
  description = "Security group for ${local.name_prefix} web server"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.your_ip]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}

# ─── EC2 Instance ─────────────────────────────────────────────────────────────

resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = var.key_pair_name != "" ? var.key_pair_name : null
  monitoring             = local.is_production

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  user_data = var.install_nginx ? base64encode(<<-EOT
    #!/bin/bash
    set -e

    # Update system
    dnf update -y

    # Install nginx
    dnf install -y nginx

    # Create a custom index page
    cat > /usr/share/nginx/html/index.html <<HTML
    <!DOCTYPE html>
    <html>
    <head><title>${local.name_prefix}</title></head>
    <body>
      <h1>🚀 ${local.name_prefix}</h1>
      <p>Deployed by Terraform</p>
      <p>Environment: ${var.environment}</p>
      <p>Instance ID: $(curl -s http://169.254.169.254/latest/meta-data/instance-id)</p>
      <p>Region: ${var.aws_region}</p>
    </body>
    </html>
    HTML

    # Enable and start nginx
    systemctl enable nginx
    systemctl start nginx
  EOT
  ) : null

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-web"
  })
}

# ─── Elastic IP ───────────────────────────────────────────────────────────────

resource "aws_eip" "web" {
  instance = aws_instance.web.id
  domain   = "vpc"

  tags = local.common_tags

  depends_on = [aws_instance.web]
}
