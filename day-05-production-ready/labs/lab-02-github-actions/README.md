# Lab 02 — GitHub Actions CI/CD Pipeline for Terraform

**Duration:** ~60 minutes
**Difficulty:** Advanced
**Requires:** GitHub account, AWS account

---

## Objectives
- Create a GitHub Actions workflow that plans on PR
- Post plan output as a PR comment
- Apply on merge to main
- Add security scanning to the pipeline

---

## Step 1: Repository Setup

```bash
# Create a new Git repo for this lab
git init terraform-cicd-lab
cd terraform-cicd-lab

# Create the directory structure
mkdir -p .github/workflows
mkdir -p infrastructure
```

---

## Step 2: Terraform Configuration

Create `infrastructure/main.tf`:
```hcl
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "YOUR_STATE_BUCKET"
    key            = "cicd-lab/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "app" {
  bucket = "cicd-lab-app-${data.aws_caller_identity.current.account_id}"
}

data "aws_caller_identity" "current" {}

output "bucket_name" {
  value = aws_s3_bucket.app.bucket
}
```

---

## Step 3: GitHub Actions — Plan Workflow

Create `.github/workflows/terraform-plan.yml`:

```yaml
name: Terraform Plan

on:
  pull_request:
    branches: [main]
    paths:
      - 'infrastructure/**'
      - '.github/workflows/terraform-*.yml'

permissions:
  id-token: write      # For OIDC auth
  contents: read
  pull-requests: write # For PR comments

jobs:
  terraform-plan:
    name: Terraform Plan
    runs-on: ubuntu-latest

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Configure AWS credentials (OIDC)
        uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::${{ secrets.AWS_ACCOUNT_ID }}:role/github-actions-terraform
          aws-region: us-east-1

      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "~1.7"

      - name: Terraform Format Check
        id: fmt
        run: terraform fmt -check -recursive
        working-directory: infrastructure
        continue-on-error: true

      - name: Terraform Init
        id: init
        run: terraform init
        working-directory: infrastructure

      - name: Terraform Validate
        id: validate
        run: terraform validate
        working-directory: infrastructure

      - name: Terraform Plan
        id: plan
        run: |
          terraform plan -no-color -out=tfplan 2>&1 | tee plan_output.txt
          echo "PLAN_EXIT_CODE=${PIPESTATUS[0]}" >> $GITHUB_ENV
        working-directory: infrastructure
        continue-on-error: true

      - name: Comment Plan on PR
        uses: actions/github-script@v7
        if: github.event_name == 'pull_request'
        with:
          script: |
            const fs = require('fs');
            const plan = fs.readFileSync('infrastructure/plan_output.txt', 'utf8');
            const maxLength = 60000;
            const truncated = plan.length > maxLength
              ? plan.substring(0, maxLength) + '\n\n... Plan truncated (too long)'
              : plan;

            const body = `## Terraform Plan Results

            | Step | Result |
            |------|--------|
            | Format | ${{ steps.fmt.outcome == 'success' && '✅' || '❌' }} |
            | Init   | ${{ steps.init.outcome == 'success' && '✅' || '❌' }} |
            | Validate | ${{ steps.validate.outcome == 'success' && '✅' || '❌' }} |
            | Plan | ${{ steps.plan.outcome == 'success' && '✅' || '❌' }} |

            <details><summary>Show Plan</summary>

            \`\`\`hcl
            ${truncated}
            \`\`\`

            </details>

            *Triggered by: @${{ github.actor }}*`;

            github.rest.issues.createComment({
              issue_number: context.issue.number,
              owner: context.repo.owner,
              repo: context.repo.repo,
              body: body
            });

      - name: Security Scan with tfsec
        uses: aquasecurity/tfsec-action@v1.0.0
        with:
          working_directory: infrastructure
          soft_fail: true  # Don't fail PR, just report

      - name: Fail if plan failed
        if: env.PLAN_EXIT_CODE != '0'
        run: exit 1
```

---

## Step 4: GitHub Actions — Apply Workflow

Create `.github/workflows/terraform-apply.yml`:

```yaml
name: Terraform Apply

on:
  push:
    branches: [main]
    paths:
      - 'infrastructure/**'

permissions:
  id-token: write
  contents: read

jobs:
  terraform-apply:
    name: Terraform Apply
    runs-on: ubuntu-latest
    environment: production  # Requires manual approval

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::${{ secrets.AWS_ACCOUNT_ID }}:role/github-actions-terraform
          aws-region: us-east-1

      - name: Setup Terraform
        uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "~1.7"

      - name: Terraform Init
        run: terraform init
        working-directory: infrastructure

      - name: Terraform Plan (save to file)
        run: terraform plan -out=tfplan
        working-directory: infrastructure

      - name: Terraform Apply (from plan file)
        run: terraform apply -auto-approve tfplan
        working-directory: infrastructure
```

---

## Step 5: AWS OIDC Setup for GitHub Actions

Instead of long-lived AWS credentials, use OIDC (OpenID Connect):

```bash
# Create the IAM OIDC provider for GitHub
aws iam create-open-id-connect-provider \
  --url "https://token.actions.githubusercontent.com" \
  --client-id-list "sts.amazonaws.com" \
  --thumbprint-list "6938fd4d98bab03faadb97b34396831e3780aea1"

# Create IAM role for GitHub Actions
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

cat > trust-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {
      "Federated": "arn:aws:iam::${ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com"
    },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
      },
      "StringLike": {
        "token.actions.githubusercontent.com:sub": "repo:YOUR_ORG/YOUR_REPO:*"
      }
    }
  }]
}
EOF

aws iam create-role \
  --role-name github-actions-terraform \
  --assume-role-policy-document file://trust-policy.json

# Attach permissions (limit in production!)
aws iam attach-role-policy \
  --role-name github-actions-terraform \
  --policy-arn arn:aws:iam::aws:policy/PowerUserAccess
```

---

## Step 6: Add GitHub Secrets

In your GitHub repo: Settings → Secrets → Actions:
- `AWS_ACCOUNT_ID` = your AWS account ID

---

## Step 7: Test the Pipeline

```bash
# Push to a feature branch
git checkout -b feat/add-bucket
# Edit infrastructure/main.tf
git add . && git commit -m "Add S3 bucket"
git push origin feat/add-bucket

# Create PR on GitHub
# Watch the Actions tab for the plan workflow
# Review the plan comment on the PR
# Merge the PR → apply workflow runs
```

## ✅ Checklist

- [ ] GitHub Actions plan workflow created
- [ ] GitHub Actions apply workflow created
- [ ] AWS OIDC authentication configured
- [ ] Plan output appears as PR comment
- [ ] Security scan runs on PR
- [ ] Apply triggers on merge to main
