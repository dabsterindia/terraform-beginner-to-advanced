# Day 5 Project — Multi-Environment Production Infrastructure

**Duration:** ~2 hours
**Difficulty:** Advanced
**Requires:** AWS account, GitHub account

---

## Project Description

Build a **complete multi-environment infrastructure** with:
- Separate dev/staging/prod environments
- Shared modules
- Remote state with environment isolation
- GitHub Actions CI/CD pipeline
- Security scanning on every PR
- Cost estimation in pull requests
- Drift detection via scheduled workflow

---

## Repository Structure

```
production-infra/
├── .github/
│   └── workflows/
│       ├── terraform-plan.yml      # Run plan on PR
│       ├── terraform-apply.yml     # Apply on merge
│       └── drift-detection.yml     # Scheduled drift check
├── modules/
│   ├── networking/                 # VPC, subnets, IGW, NAT
│   └── webserver/                  # EC2, ASG, ALB, SG
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   ├── backend.tf
│   │   └── terraform.tfvars
│   ├── staging/
│   │   ├── main.tf
│   │   ├── backend.tf
│   │   └── terraform.tfvars
│   └── prod/
│       ├── main.tf
│       ├── backend.tf
│       └── terraform.tfvars
└── tests/
    ├── networking.tftest.hcl
    └── webserver.tftest.hcl
```

---

## Environment Comparison

| Setting | Dev | Staging | Prod |
|---------|-----|---------|------|
| Instance type | t3.micro | t3.small | t3.medium |
| Min instances | 1 | 2 | 3 |
| Max instances | 2 | 4 | 10 |
| Monitoring | off | on | on |
| Multi-AZ DB | no | no | yes |
| Backup retention | 1 day | 7 days | 30 days |
| State bucket key | dev/tf.tfstate | staging/tf.tfstate | prod/tf.tfstate |

---

## Drift Detection Workflow

A nightly workflow runs `terraform plan` and alerts on Slack if there's drift:

```yaml
# .github/workflows/drift-detection.yml
name: Drift Detection

on:
  schedule:
    - cron: '0 9 * * *'  # Daily at 9 AM UTC

jobs:
  detect-drift:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        environment: [dev, staging, prod]
    steps:
      - uses: actions/checkout@v4
      - name: Check for drift in ${{ matrix.environment }}
        run: |
          cd environments/${{ matrix.environment }}
          terraform init -input=false
          terraform plan -detailed-exitcode -input=false
          # Exit code 2 means there are changes (drift)
          if [ $? -eq 2 ]; then
            echo "DRIFT DETECTED in ${{ matrix.environment }}!"
            # Alert via Slack webhook, PagerDuty, etc.
          fi
```

---

## Getting Started

```bash
# 1. Clone and set up
git clone <this-repo>
cd production-infra

# 2. Create state resources (bootstrap)
bash scripts/bootstrap.sh

# 3. Deploy dev environment
cd environments/dev
terraform init
terraform apply

# 4. Deploy staging
cd ../staging
terraform init
terraform apply

# 5. Set up GitHub Actions
# Add AWS_ACCOUNT_ID to GitHub Secrets
# Create the OIDC role in AWS (see lab-02-github-actions)
```

---

## Key Patterns Demonstrated

1. **DRY modules** — Networking and webserver modules used by all 3 environments
2. **Environment isolation** — Separate state files, separate apply commands
3. **GitOps flow** — All changes via PR, auto-apply on merge
4. **Security by default** — tfsec runs on every PR
5. **Cost awareness** — Infracost diffs on every PR
6. **Drift detection** — Nightly scheduled plan
