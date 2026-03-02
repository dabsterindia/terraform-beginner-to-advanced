# Day 5: Production-Ready Terraform — CI/CD, Testing & Best Practices

## 🎯 Learning Objectives

By the end of Day 5, you will:
- Set up Terraform Cloud for remote operations
- Build a GitHub Actions CI/CD pipeline for Terraform
- Write Terraform tests (built-in `terraform test`)
- Apply security scanning with `tfsec` and `checkov`
- Implement cost estimation with Infracost
- Understand production best practices
- Structure a multi-environment repository

---

## 📖 Theory (90 minutes)

### Production Terraform Repository Structure

```
infrastructure/
├── .github/
│   └── workflows/
│       ├── terraform-plan.yml    # PR: run plan
│       └── terraform-apply.yml   # main: run apply
├── environments/
│   ├── dev/
│   │   ├── main.tf               # Calls modules
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── terraform.tfvars      # Dev-specific values
│   │   └── backend.tf            # Dev state location
│   ├── staging/
│   │   └── ... (same structure)
│   └── prod/
│       └── ... (same structure)
└── modules/
    ├── vpc/
    ├── eks/
    └── rds/
```

### Terraform Cloud

Terraform Cloud provides:
- Remote state management (no S3 setup needed)
- Remote plan/apply (runs on HCP infrastructure)
- Policy as code (Sentinel)
- Team permissions
- VCS integration (auto-plan on PRs)
- Cost estimation

**Free tier:** Up to 500 resources/month

**Setup:**
```hcl
# backend.tf
terraform {
  cloud {
    organization = "my-org"

    workspaces {
      name = "my-app-dev"
    }
  }
}
```

```bash
# Login to Terraform Cloud
terraform login

# Init with cloud backend
terraform init
```

### GitHub Actions CI/CD Pipeline

**Workflow: Plan on PR, Apply on Merge**

```
Developer pushes to feature branch
    │
    ▼
GitHub Actions: terraform plan
    │
    ▼
Plan output posted to PR as comment
    │
    ▼ (PR approved & merged)
GitHub Actions: terraform apply
    │
    ▼
Infrastructure updated
```

### Security Scanning

```bash
# tfsec — static analysis for security issues
brew install tfsec
tfsec .

# checkov — compliance checks
pip install checkov
checkov -d .

# terrascan — multi-framework scanner
brew install terrascan
terrascan scan

# trivy — vulnerability scanner
brew install trivy
trivy config .
```

### Cost Estimation with Infracost

```bash
# Install
brew install infracost
infracost auth login

# Show cost breakdown
infracost breakdown --path .

# Generate HTML report
infracost output --format html --out-file report.html

# CI/CD: post cost diff to PR
infracost diff --path . --format json
```

### Terraform Test (Built-in, v1.6+)

```hcl
# tests/vpc.tftest.hcl
run "create_vpc" {
  command = plan   # or "apply"

  variables {
    vpc_cidr = "10.0.0.0/16"
    name     = "test-vpc"
  }

  assert {
    condition     = aws_vpc.this.cidr_block == "10.0.0.0/16"
    error_message = "VPC CIDR does not match"
  }

  assert {
    condition     = aws_vpc.this.enable_dns_hostnames == true
    error_message = "DNS hostnames must be enabled"
  }
}
```

```bash
terraform test
```

### Production Best Practices

**1. Never use `default` workspace in production:**
```bash
# Each environment has its own directory
cd environments/prod && terraform apply
```

**2. Always use `-lock=true` (default) and never skip:**
```bash
# Good
terraform apply

# BAD — never do this in production
terraform apply -lock=false
```

**3. Use a plan file in CI/CD:**
```bash
# Step 1: Create plan and save to file
terraform plan -out=tfplan

# Step 2: Apply exactly that plan (no prompt, no surprises)
terraform apply tfplan
```

**4. Protect sensitive outputs:**
```hcl
output "db_password" {
  value     = aws_db_instance.main.password
  sensitive = true   # Hidden in CLI, still in state
}
```

**5. Tag everything:**
```hcl
provider "aws" {
  default_tags {
    tags = {
      ManagedBy   = "terraform"
      Repository  = "github.com/org/infra"
      Environment = var.environment
      Owner       = "platform-team"
      CostCenter  = "engineering"
    }
  }
}
```

**6. Use versions.tf to pin everything:**
```hcl
terraform {
  required_version = "~> 1.6"   # Pin Terraform version

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.31"        # Pin provider version
    }
  }
}
```

**7. README every module:**
Every module should have:
- What it creates
- Required inputs
- Optional inputs
- Outputs
- Example usage
- Requirements (Terraform version, provider version)

**8. Pre-commit hooks:**
```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/antonbabenko/pre-commit-terraform
    rev: v1.83.5
    hooks:
      - id: terraform_fmt
      - id: terraform_validate
      - id: terraform_docs
      - id: terraform_tfsec
      - id: terraform_checkov
```

---

## 🧪 Labs

### [Lab 01 — Remote Backend & Terraform Cloud](./labs/lab-01-remote-backend/)
Set up S3 + DynamoDB backend or Terraform Cloud.

### [Lab 02 — GitHub Actions Pipeline](./labs/lab-02-github-actions/)
Build a full CI/CD pipeline for Terraform.

---

## ✅ Tasks

See [tasks/README.md](./tasks/README.md)

---

## 🏗️ Day 5 Project

See [project/README.md](./project/README.md) — Multi-environment production infrastructure with full CI/CD.

---

## 🔑 Key Takeaways

- Use Terraform Cloud or S3 + DynamoDB for remote state in all team environments
- CI/CD: plan on PR, apply on merge to main
- Always save plan to file and apply that exact plan in CI
- Security scan every PR with tfsec or checkov
- Write Terraform tests for critical modules
- Tag everything, pin all versions

---

## 🎓 Course Complete!

After Day 5, proceed to the **[Final Projects](../final-projects/)** to build real multi-cloud infrastructure!
