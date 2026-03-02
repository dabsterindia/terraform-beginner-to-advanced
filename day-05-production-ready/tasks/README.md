# Day 5 — Tasks & Practice Exercises

---

## Task 1: Terraform Test ⭐⭐

Write a test for the VPC module you built on Day 3:

```hcl
# modules/vpc/tests/vpc.tftest.hcl

run "valid_vpc_creation" {
  command = plan

  variables {
    name               = "test-vpc"
    cidr_block         = "10.0.0.0/16"
    availability_zones = ["us-east-1a", "us-east-1b"]
  }

  assert {
    condition     = aws_vpc.this.cidr_block == "10.0.0.0/16"
    error_message = "VPC CIDR block must match input"
  }

  assert {
    condition     = aws_vpc.this.enable_dns_hostnames == true
    error_message = "DNS hostnames must be enabled"
  }
}

run "subnet_count_matches_azs" {
  command = plan

  variables {
    name               = "test-vpc"
    availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
    public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
    private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
  }

  assert {
    condition     = length(aws_subnet.public) == 3
    error_message = "Should create one public subnet per AZ"
  }
}
```

```bash
cd modules/vpc
terraform test
```

---

## Task 2: Pre-commit Hooks Setup ⭐⭐

Set up pre-commit hooks for Terraform:

```bash
# Install pre-commit
pip install pre-commit

# Install terraform-docs
brew install terraform-docs

# Create .pre-commit-config.yaml
cat > .pre-commit-config.yaml << 'EOF'
repos:
  - repo: https://github.com/antonbabenko/pre-commit-terraform
    rev: v1.83.5
    hooks:
      - id: terraform_fmt
      - id: terraform_validate
      - id: terraform_docs
        args:
          - --hook-config=--path-to-file=README.md
          - --hook-config=--add-to-existing-file=true
EOF

# Install hooks
pre-commit install

# Test it
git add .
git commit -m "test pre-commit"
# Hooks will run before commit succeeds
```

---

## Task 3: Infracost Integration ⭐⭐⭐

1. Install Infracost and authenticate
2. Run a cost breakdown on the Day 4 ASG project
3. Generate an HTML report
4. Find which resource costs the most
5. Add Infracost to a GitHub Actions workflow

```bash
brew install infracost
infracost auth login

cd day-04-advanced-concepts/project/
infracost breakdown --path . --format table
infracost output --path . --format html --out-file cost-report.html
open cost-report.html
```

---

## Task 4: Security Hardening Review ⭐⭐⭐

Run tfsec and checkov against your Day 4 project and fix all HIGH severity findings:

```bash
# Install tools
brew install tfsec
pip install checkov

cd day-04-advanced-concepts/project/

# Run scans
tfsec .
checkov -d .

# Common findings to fix:
# - S3 bucket logging not enabled
# - EC2 instance metadata tokens not required
# - Security group allows 0.0.0.0/0 on SSH
# - EBS encryption not enabled (should be, but check)
```

Fix all HIGH severity issues and document what you changed.

---

## Task 5: Multi-Environment Structure ⭐⭐⭐

Refactor the Day 2 project into a multi-environment structure:

```
multi-env/
├── modules/
│   └── webserver/           # Reusable module
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── environments/
│   ├── dev/
│   │   ├── main.tf          # Calls webserver module
│   │   ├── terraform.tfvars # dev-specific values
│   │   └── backend.tf       # dev state location
│   └── prod/
│       ├── main.tf
│       ├── terraform.tfvars # prod-specific values
│       └── backend.tf       # prod state location
└── .github/
    └── workflows/
        └── terraform.yml    # Deploy based on branch
```

Deploy to dev and prod separately.

---

## ✅ Checklist

- [ ] Task 1: Terraform tests written and passing
- [ ] Task 2: Pre-commit hooks configured
- [ ] Task 3: Infracost report generated
- [ ] Task 4: Security findings fixed
- [ ] Task 5: Multi-environment structure implemented
