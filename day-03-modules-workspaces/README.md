# Day 3: Modules, Workspaces & Remote State

## 🎯 Learning Objectives

By the end of Day 3, you will:
- Create reusable Terraform modules
- Use modules from the Terraform Registry
- Manage multiple environments with workspaces
- Store state remotely (S3 + DynamoDB)
- Understand module inputs, outputs, and versioning
- Build a complete VPC module from scratch

---

## 📖 Theory (60 minutes)

### What are Modules?

A **module** is a container for multiple resources that are used together. Every Terraform configuration has a **root module** (the current directory). You can call **child modules** from within it.

```
root/
├── main.tf         ← Root module (calls child modules)
├── variables.tf
├── outputs.tf
└── modules/
    ├── vpc/        ← Child module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── ec2/        ← Another child module
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

### Why Use Modules?

| Without Modules | With Modules |
|----------------|--------------|
| Copy-paste same VPC code for every environment | Write once, reuse everywhere |
| Hard to maintain consistency | One change updates all usages |
| Team members recreate the wheel | Shared library of tested infrastructure |
| No abstraction | Hide complexity, expose only what matters |

### Module Structure

```hcl
# modules/vpc/variables.tf
variable "cidr_block" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

# modules/vpc/main.tf
resource "aws_vpc" "this" {
  cidr_block = var.cidr_block
}

# modules/vpc/outputs.tf
output "vpc_id" {
  value = aws_vpc.this.id
}
```

### Calling a Module

```hcl
# root/main.tf — calling a local module
module "vpc" {
  source = "./modules/vpc"           # Local path

  # Input variables (must match module's variables.tf)
  cidr_block = "10.0.0.0/16"
  project    = "my-app"
}

# Using module outputs
resource "aws_instance" "web" {
  subnet_id = module.vpc.public_subnet_ids[0]   # module.NAME.OUTPUT
}

# Calling a Registry module
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"    # Registry format
  version = "~> 5.0"                            # Always pin version!

  name = "my-vpc"
  cidr = "10.0.0.0/16"
}
```

### Module Sources

```hcl
# Local path
source = "./modules/vpc"
source = "../shared/modules/vpc"

# Terraform Registry (public)
source = "terraform-aws-modules/vpc/aws"

# GitHub
source = "github.com/org/repo//modules/vpc"
source = "github.com/org/repo//modules/vpc?ref=v1.0.0"

# Git with SSH
source = "git::ssh://git@github.com/org/repo.git//modules/vpc"

# S3
source = "s3::https://s3.amazonaws.com/bucket/module.zip"
```

### Workspaces

Workspaces allow you to **manage multiple state files** from the same configuration. Perfect for dev/staging/prod environments.

```bash
# List workspaces (default is always there)
terraform workspace list

# Create a new workspace
terraform workspace new dev
terraform workspace new staging
terraform workspace new prod

# Switch workspace
terraform workspace select dev

# Show current workspace
terraform workspace show

# Delete workspace (must be empty)
terraform workspace delete dev
```

**Using workspace in code:**
```hcl
locals {
  env = terraform.workspace  # "dev", "staging", "prod"

  instance_count = {
    dev     = 1
    staging = 2
    prod    = 4
  }

  size = {
    dev     = "t3.micro"
    staging = "t3.small"
    prod    = "t3.large"
  }
}

resource "aws_instance" "web" {
  count         = local.instance_count[local.env]
  instance_type = local.size[local.env]
}
```

**Workspace limitations:**
- State files are still in same backend (just different paths)
- Config must work for all environments
- Better for simple setups; use separate directories/repos for true isolation

### Remote State (S3 Backend)

By default, state is stored **locally** in `terraform.tfstate`. For teams, you need **remote state**.

```hcl
# backend.tf
terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket"
    key            = "project/environment/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true                  # Server-side encryption

    # DynamoDB for state locking (prevents concurrent applies)
    dynamodb_table = "terraform-state-lock"
  }
}
```

**Create the S3 bucket and DynamoDB table first:**
```hcl
# bootstrap/main.tf (create these manually, not via Terraform!)
resource "aws_s3_bucket" "state" {
  bucket = "my-terraform-state-bucket"
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"  # Keep history of state changes!
  }
}

resource "aws_dynamodb_table" "lock" {
  name         = "terraform-state-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
```

### Remote State Data Source

Share outputs between different Terraform configurations:

```hcl
# In networking/outputs.tf
output "vpc_id" {
  value = aws_vpc.main.id
}

# In app/main.tf — read networking's state
data "terraform_remote_state" "networking" {
  backend = "s3"
  config = {
    bucket = "my-terraform-state-bucket"
    key    = "networking/terraform.tfstate"
    region = "us-east-1"
  }
}

resource "aws_instance" "app" {
  subnet_id = data.terraform_remote_state.networking.outputs.public_subnet_id
}
```

---

## 🧪 Labs

### [Lab 01 — Creating a Custom Module](./labs/lab-01-creating-modules/)
Build a reusable VPC module from scratch.

### [Lab 02 — Workspaces](./labs/lab-02-workspaces/)
Use workspaces to deploy the same config to dev and prod.

---

## ✅ Tasks

See [tasks/README.md](./tasks/README.md)

---

## 🏗️ Day 3 Project

See [project/README.md](./project/README.md) — Build a complete VPC with public and private subnets using your own module.

---

## 🔑 Key Takeaways

- Modules = reusable, tested infrastructure building blocks
- Always pin module versions from the Registry
- Workspaces give multiple state files from one config
- Remote state (S3 + DynamoDB) is required for team collaboration
- Use `terraform_remote_state` data source to share outputs across configurations

---

## ➡️ Next: [Day 4 — Advanced HCL & Dynamic Infrastructure](../day-04-advanced-concepts/)
