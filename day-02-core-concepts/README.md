# Day 2: Providers, Variables, Data Sources & State

## 🎯 Learning Objectives

By the end of Day 2, you will:
- Configure cloud providers (AWS) with authentication
- Master all types of variables: input, local, output
- Use data sources to query existing infrastructure
- Understand Terraform state in depth
- Use `terraform.tfvars` for configuration
- Create your first real cloud resource (AWS EC2)

---

## 📖 Theory (60 minutes)

### Providers Deep Dive

Providers are plugins that Terraform uses to interact with APIs. Every resource belongs to a provider.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"  # namespace/provider-name
      version = "~> 5.0"         # version constraint
    }
  }
}

provider "aws" {
  region  = "us-east-1"

  # Authentication options (choose one):
  # 1. Environment variables: AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY
  # 2. AWS CLI profile: profile = "my-profile"
  # 3. IAM Role (for EC2/Lambda): no config needed
  # 4. Hardcoded (NEVER do this): access_key = "..." secret_key = "..."
}
```

**Version Constraints:**
```hcl
version = "5.0.0"    # Exact version only
version = ">= 5.0"   # At least 5.0
version = "~> 5.0"   # 5.x.x (patch and minor updates, no major)
version = "~> 5.0.0" # 5.0.x (patch updates only)
version = ">= 4.0, < 6.0"  # Range
```

### Variables — Full Reference

**1. Input Variables** (defined by the module, set by the caller)

```hcl
# Simple string
variable "region" {
  type    = string
  default = "us-east-1"
}

# Number
variable "port" {
  type    = number
  default = 8080
}

# Boolean
variable "enable_monitoring" {
  type    = bool
  default = true
}

# List of strings
variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

# Map
variable "tags" {
  type = map(string)
  default = {
    Project = "my-app"
    Env     = "dev"
  }
}

# Object with specific shape
variable "server_config" {
  type = object({
    instance_type = string
    disk_size     = number
    enable_public = bool
  })
  default = {
    instance_type = "t3.micro"
    disk_size     = 20
    enable_public = false
  }
}

# With validation
variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}
```

**Setting variable values (in order of precedence, highest first):**
1. `-var` flag: `terraform apply -var="region=eu-west-1"`
2. `-var-file` flag: `terraform apply -var-file="prod.tfvars"`
3. `*.auto.tfvars` files (auto-loaded)
4. `terraform.tfvars` file (auto-loaded)
5. Environment variables: `TF_VAR_region=eu-west-1`
6. Default value in `variable` block

**2. Local Values** (computed within the configuration)

```hcl
locals {
  # Combine multiple values into one
  common_tags = merge(var.tags, {
    ManagedBy = "terraform"
    Timestamp = timestamp()
  })

  # Compute derived values
  is_prod     = var.environment == "prod"
  instance_type = local.is_prod ? "t3.large" : "t3.micro"
  name_prefix = "${var.project}-${var.environment}"
}

# Usage:
resource "aws_instance" "web" {
  instance_type = local.instance_type
  tags          = local.common_tags
}
```

**3. Output Values** (values exported from the module)

```hcl
output "instance_ip" {
  description = "Public IP of the web server"
  value       = aws_instance.web.public_ip

  # Mark as sensitive (hidden in CLI output, still in state)
  sensitive   = false
}

output "connection_string" {
  description = "Database connection string"
  value       = "postgres://user:pass@${aws_db_instance.main.endpoint}/db"
  sensitive   = true  # Won't be printed to console
}
```

### Data Sources

Data sources let you **query existing infrastructure** without managing it.

```hcl
# Query the latest Ubuntu AMI from AWS
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]  # Canonical's AWS account ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-*-22.04-amd64-server-*"]
  }
}

# Use the AMI in a resource
resource "aws_instance" "web" {
  ami = data.aws_ami.ubuntu.id   # References the data source
}

# Other common data sources:
data "aws_vpc" "default" {
  default = true
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

output "account_id" {
  value = data.aws_caller_identity.current.account_id
}
```

### State Management

The **state file** (`terraform.tfstate`) is Terraform's source of truth.

```
Real World Infrastructure
        ↕ (Terraform compares)
   State File (.tfstate)
        ↕ (matches)
  Configuration (.tf files)
```

**State commands:**

```bash
terraform state list                    # List all resources
terraform state show aws_instance.web   # Show resource details
terraform state mv old_name new_name    # Rename a resource in state
terraform state rm aws_instance.web     # Remove from state (doesn't delete resource!)
terraform state pull                    # Download remote state
terraform state push                    # Upload state (dangerous!)
```

**Sensitive data in state:**
The state file stores **all resource attributes**, including secrets! Never commit it to version control. Use remote backends (Day 3) for team environments.

### AWS Authentication Setup

```bash
# Option 1: AWS CLI (recommended for local dev)
aws configure
# Enter: Access Key ID, Secret Access Key, Region, Output format

# Option 2: Environment variables
export AWS_ACCESS_KEY_ID="your-key-id"
export AWS_SECRET_ACCESS_KEY="your-secret"
export AWS_DEFAULT_REGION="us-east-1"

# Option 3: Named profile
aws configure --profile my-project
# Then use: provider "aws" { profile = "my-project" }

# Verify authentication
aws sts get-caller-identity
```

---

## 🧪 Labs

### [Lab 01 — Providers & Authentication](./labs/lab-01-providers/)
Configure the AWS provider and create your first cloud resource.

### [Lab 02 — Variables & Outputs](./labs/lab-02-variables-outputs/)
Master all variable types, locals, and outputs.

---

## ✅ Tasks

See [tasks/README.md](./tasks/README.md) for today's practice exercises.

---

## 🏗️ Day 2 Project

See [project/README.md](./project/README.md) — Deploy a configurable EC2 instance with all best practices.

---

## 🔑 Key Takeaways

- Always use environment variables or IAM roles for AWS auth — never hardcode credentials
- Variables have 6 sources of values, with `-var` flag having highest precedence
- Use `locals` for computed values that depend on other values
- Data sources read existing infrastructure without managing it
- State file is Terraform's memory — protect it like a database

---

## ➡️ Next: [Day 3 — Modules & Workspaces](../day-03-modules-workspaces/)
