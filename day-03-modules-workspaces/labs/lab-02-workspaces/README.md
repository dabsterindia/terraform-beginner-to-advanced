# Lab 02 — Terraform Workspaces

**Duration:** ~30 minutes
**Difficulty:** Intermediate
**Requires:** AWS account (uses free-tier resources)

---

## Objectives
- Create and switch between workspaces
- Use `terraform.workspace` in configurations
- Deploy different infrastructure per workspace
- Understand workspace state isolation

---

## Step 1: Create the Configuration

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

locals {
  env = terraform.workspace  # Gets current workspace name

  # Environment-specific configuration
  config = {
    default = {
      instance_type = "t3.micro"
      instance_count = 1
      enable_monitoring = false
    }
    dev = {
      instance_type = "t3.micro"
      instance_count = 1
      enable_monitoring = false
    }
    staging = {
      instance_type = "t3.small"
      instance_count = 2
      enable_monitoring = true
    }
    prod = {
      instance_type = "t3.medium"
      instance_count = 3
      enable_monitoring = true
    }
  }

  # Look up config for current workspace (fallback to "default")
  current_config = lookup(local.config, local.env, local.config["default"])
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_instance" "app" {
  count         = local.current_config.instance_count
  ami           = data.aws_ami.amazon_linux.id
  instance_type = local.current_config.instance_type
  monitoring    = local.current_config.enable_monitoring

  tags = {
    Name        = "app-${local.env}-${count.index + 1}"
    Environment = local.env
    ManagedBy   = "terraform"
  }
}

output "workspace" {
  value = terraform.workspace
}

output "instance_ids" {
  value = aws_instance.app[*].id
}

output "instance_count" {
  value = local.current_config.instance_count
}

output "instance_type" {
  value = local.current_config.instance_type
}
```

---

## Step 2: Work with Workspaces

```bash
# Initialize
terraform init

# See current workspace (default)
terraform workspace show

# List all workspaces
terraform workspace list

# Apply in default workspace
terraform plan    # Notice: 1 instance of t3.micro

# Create and switch to dev workspace
terraform workspace new dev
terraform workspace show   # Shows "dev"

# Plan in dev workspace
terraform plan    # Still 1 instance of t3.micro for "dev"
terraform apply

# Create and switch to staging
terraform workspace new staging
terraform plan    # Now shows 2 instances of t3.small!
```

---

## Step 3: Observe State Isolation

```bash
# Look at state files structure
ls .terraform/

# Each workspace has its own state
terraform workspace select dev
terraform state list   # Shows dev instances

terraform workspace select staging
terraform state list   # Shows staging instances — completely separate!
```

---

## Step 4: Clean Up

```bash
# Must switch to a workspace and destroy before deleting
terraform workspace select dev
terraform destroy

terraform workspace select staging
terraform destroy

terraform workspace select default
terraform workspace delete dev
terraform workspace delete staging
```

---

## ✅ Checklist

- [ ] Created dev and staging workspaces
- [ ] Observed different infrastructure per workspace
- [ ] Understood state isolation between workspaces
- [ ] Cleaned up all workspaces
- [ ] Can explain when to use workspaces vs separate directories

---

## 📝 Workspace vs. Separate Directories

| Aspect | Workspaces | Separate Directories |
|--------|-----------|---------------------|
| Code duplication | None | Some |
| State isolation | Same backend, different keys | Can be completely separate |
| Config differences | Limited (lookup maps) | Full flexibility |
| Team access control | Harder | Easier (per-directory) |
| Best for | Similar environments | Very different configs |
