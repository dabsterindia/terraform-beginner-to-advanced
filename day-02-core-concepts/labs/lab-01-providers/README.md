# Lab 01 — Providers & AWS Authentication

**Duration:** ~30 minutes
**Difficulty:** Beginner
**Requires:** AWS account (free tier)

---

## Objectives
- Configure the AWS provider
- Set up authentication securely
- Query AWS data sources
- Create a simple AWS resource

---

## Step 1: Set Up AWS Authentication

```bash
# Install AWS CLI if not already installed
# macOS:
brew install awscli

# Linux:
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip && sudo ./aws/install

# Configure
aws configure
```

When prompted, enter:
- **AWS Access Key ID:** (from IAM → Your user → Security credentials)
- **AWS Secret Access Key:** (shown only once when created)
- **Default region:** `us-east-1`
- **Default output format:** `json`

**Verify authentication:**
```bash
aws sts get-caller-identity
```

Expected output:
```json
{
    "UserId": "AIDA...",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/your-username"
}
```

---

## Step 2: Configure the AWS Provider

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
  region = "us-east-1"

  default_tags {
    tags = {
      ManagedBy = "terraform"
      Lab       = "day-02-lab-01"
    }
  }
}
```

Initialize:
```bash
terraform init
```

This downloads the AWS provider (~50MB). You'll see it in `.terraform/providers/`.

---

## Step 3: Query Data Sources

Add to `main.tf`:

```hcl
# Get current AWS account info
data "aws_caller_identity" "current" {}

# Get available AZs in the region
data "aws_availability_zones" "available" {
  state = "available"
}

# Get the default VPC
data "aws_vpc" "default" {
  default = true
}

# Output everything
output "account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "availability_zones" {
  value = data.aws_availability_zones.available.names
}

output "default_vpc_id" {
  value = data.aws_vpc.default.id
}

output "default_vpc_cidr" {
  value = data.aws_vpc.default.cidr_block
}
```

Run:
```bash
terraform plan   # Data sources are read during plan
terraform apply
```

Notice: data sources don't appear in the plan as "to create" — they just read existing data.

---

## Step 4: Create an S3 Bucket (Free Tier Safe)

Add to `main.tf`:

```hcl
# S3 bucket - name must be globally unique!
resource "aws_s3_bucket" "lab" {
  bucket = "terraform-lab-${data.aws_caller_identity.current.account_id}-01"
}

# Block all public access (best practice)
resource "aws_s3_bucket_public_access_block" "lab" {
  bucket = aws_s3_bucket.lab.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "bucket_name" {
  value = aws_s3_bucket.lab.bucket
}

output "bucket_arn" {
  value = aws_s3_bucket.lab.arn
}
```

```bash
terraform plan
terraform apply
```

Verify in AWS Console: S3 → You should see your bucket.

---

## Step 5: Clean Up

```bash
terraform destroy
```

**Always destroy lab resources to avoid charges!**

---

## ✅ Lab Complete Checklist

- [ ] AWS CLI configured and `aws sts get-caller-identity` works
- [ ] AWS provider initialized with `terraform init`
- [ ] Data sources queried (account ID, AZs, VPC)
- [ ] S3 bucket created successfully
- [ ] Resources destroyed with `terraform destroy`

---

## 🔐 Security Notes

- **Never** put AWS credentials in `.tf` files
- **Never** commit `terraform.tfvars` if it contains credentials
- Use IAM roles for production workloads
- The `default_tags` block applies tags to all resources — great for cost tracking
