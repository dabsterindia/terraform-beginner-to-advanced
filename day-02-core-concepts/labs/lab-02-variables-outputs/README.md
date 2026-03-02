# Lab 02 — Variables, Locals & Outputs

**Duration:** ~40 minutes
**Difficulty:** Beginner-Intermediate
**Requires:** AWS account (free tier) or use local provider alternative

---

## Objectives
- Use all variable types: string, number, bool, list, map, object
- Create local values for computed data
- Define outputs with descriptions and sensitivity
- Override variables multiple ways

---

## Step 1: Variables File

Create `variables.tf`:

```hcl
variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "tf-learning"

  validation {
    condition     = length(var.project_name) <= 20
    error_message = "Project name must be 20 characters or less."
  }
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "instance_count" {
  description = "Number of instances to create"
  type        = number
  default     = 1
}

variable "enable_monitoring" {
  description = "Enable detailed monitoring"
  type        = bool
  default     = false
}

variable "allowed_ports" {
  description = "List of ports to open in security group"
  type        = list(number)
  default     = [80, 443, 22]
}

variable "common_tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Team    = "DevOps"
    Project = "Terraform Learning"
  }
}
```

---

## Step 2: Locals

Create `locals.tf`:

```hcl
locals {
  # Derive values from variables
  is_production = var.environment == "prod"
  name_prefix   = "${var.project_name}-${var.environment}"

  # Merge common tags with resource-specific tags
  base_tags = merge(var.common_tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
  })

  # Conditional values
  instance_size = local.is_production ? "t3.medium" : "t3.micro"
  backup_enabled = local.is_production ? true : false
}
```

---

## Step 3: Main Configuration

Create `main.tf`:

```hcl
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
}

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
}

resource "aws_security_group" "web" {
  name        = "${local.name_prefix}-sg"
  description = "Security group for ${local.name_prefix}"
  tags        = local.base_tags

  dynamic "ingress" {
    for_each = var.allowed_ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  count = var.instance_count

  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = local.instance_size
  availability_zone      = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]
  vpc_security_group_ids = [aws_security_group.web.id]
  monitoring             = var.enable_monitoring

  tags = merge(local.base_tags, {
    Name = "${local.name_prefix}-${count.index + 1}"
  })
}
```

---

## Step 4: Outputs

Create `outputs.tf`:

```hcl
output "instance_ids" {
  description = "IDs of all EC2 instances"
  value       = aws_instance.web[*].id
}

output "instance_public_ips" {
  description = "Public IPs of all instances"
  value       = aws_instance.web[*].public_ip
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.web.id
}

output "is_production" {
  description = "Whether this is a production environment"
  value       = local.is_production
}

output "instance_type_used" {
  description = "Instance type selected based on environment"
  value       = local.instance_size
}
```

---

## Step 5: Test Different Variable Methods

```bash
# Method 1: Default values
terraform apply

# Method 2: -var flag
terraform apply -var="environment=staging" -var="instance_count=2"

# Method 3: -var-file flag
echo 'environment = "prod"' > prod.tfvars
terraform apply -var-file="prod.tfvars"

# Method 4: terraform.tfvars (auto-loaded)
cat > terraform.tfvars <<EOF
environment = "dev"
instance_count = 1
enable_monitoring = false
EOF
terraform apply

# Method 5: Environment variable
export TF_VAR_environment="staging"
terraform apply
unset TF_VAR_environment
```

---

## Step 6: Clean Up

```bash
terraform destroy
```

## ✅ Checklist

- [ ] Created variables.tf with 7 different variable types
- [ ] Created locals.tf with computed values
- [ ] Created outputs.tf with descriptive outputs
- [ ] Tested at least 3 methods of setting variables
- [ ] Observed how `local.instance_size` changes with environment
