# Lab 01 — Creating a Custom Terraform Module

**Duration:** ~45 minutes
**Difficulty:** Intermediate
**Requires:** AWS account

---

## Objectives
- Build a reusable `security_group` module
- Pass variables into the module
- Use module outputs in the root config
- Understand module composition

---

## Step 1: Create the Module Directory Structure

```bash
mkdir -p modules/security_group
```

Your structure will be:
```
lab-01-creating-modules/
├── main.tf              ← Root module (calls the sg module)
├── variables.tf
├── outputs.tf
└── modules/
    └── security_group/
        ├── main.tf      ← Module resources
        ├── variables.tf ← Module inputs
        └── outputs.tf   ← Module outputs
```

---

## Step 2: Create the Security Group Module

**`modules/security_group/variables.tf`:**
```hcl
variable "name" {
  description = "Name of the security group"
  type        = string
}

variable "description" {
  description = "Security group description"
  type        = string
  default     = "Managed by Terraform"
}

variable "vpc_id" {
  description = "VPC ID to create the security group in"
  type        = string
}

variable "ingress_rules" {
  description = "List of ingress rules"
  type = list(object({
    description = string
    port        = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
```

**`modules/security_group/main.tf`:**
```hcl
resource "aws_security_group" "this" {
  name        = var.name
  description = var.description
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = var.name
  })
}
```

**`modules/security_group/outputs.tf`:**
```hcl
output "id" {
  description = "Security group ID"
  value       = aws_security_group.this.id
}

output "arn" {
  description = "Security group ARN"
  value       = aws_security_group.this.arn
}

output "name" {
  description = "Security group name"
  value       = aws_security_group.this.name
}
```

---

## Step 3: Use the Module in Root Config

**`main.tf`:**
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
  region = "us-east-1"
}

data "aws_vpc" "default" {
  default = true
}

# Call our custom module for web traffic
module "web_sg" {
  source = "./modules/security_group"

  name        = "web-server-sg"
  description = "Security group for web servers"
  vpc_id      = data.aws_vpc.default.id

  ingress_rules = [
    {
      description = "HTTP"
      port        = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS"
      port        = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "SSH"
      port        = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]  # Restrict to your IP in production!
    }
  ]

  tags = {
    ManagedBy = "terraform"
    Tier      = "web"
  }
}

# Call the same module again for database traffic
module "db_sg" {
  source = "./modules/security_group"

  name        = "database-sg"
  description = "Security group for database servers"
  vpc_id      = data.aws_vpc.default.id

  ingress_rules = [
    {
      description = "PostgreSQL from web tier"
      port        = 5432
      protocol    = "tcp"
      cidr_blocks = ["10.0.0.0/8"]
    }
  ]

  tags = {
    ManagedBy = "terraform"
    Tier      = "database"
  }
}

output "web_sg_id" {
  value = module.web_sg.id
}

output "db_sg_id" {
  value = module.db_sg.id
}
```

---

## Step 4: Initialize and Apply

```bash
terraform init    # Downloads provider AND processes modules
terraform plan
terraform apply
```

Notice: in the plan output, resources are prefixed with `module.web_sg.` — this namespace prevents collisions.

---

## Step 5: Use a Registry Module

Try using a community module alongside your custom one:

```hcl
# Add to main.tf
module "key_pair" {
  source  = "terraform-aws-modules/key-pair/aws"
  version = "~> 2.0"

  key_name   = "my-key"
  public_key = file("~/.ssh/id_rsa.pub")  # Use your public key
}
```

```bash
terraform init    # Must re-init to download the new module
terraform plan
terraform apply
```

---

## Step 6: Clean Up

```bash
terraform destroy
```

## ✅ Checklist

- [ ] Created module directory structure
- [ ] Module has variables.tf, main.tf, outputs.tf
- [ ] Called module twice with different inputs
- [ ] Used module outputs in root config
- [ ] Understood module namespace in state
