# Lab 01 — Remote Backend Setup

**Duration:** ~45 minutes
**Difficulty:** Intermediate-Advanced

---

## Option A: S3 + DynamoDB Backend (AWS)

### Step 1: Create Bootstrap Resources

```bash
# Set your account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET="terraform-state-${ACCOUNT_ID}"
REGION="us-east-1"

# Create S3 bucket
aws s3api create-bucket \
  --bucket $BUCKET \
  --region $REGION

# Enable versioning (crucial for state history)
aws s3api put-bucket-versioning \
  --bucket $BUCKET \
  --versioning-configuration Status=Enabled

# Enable server-side encryption
aws s3api put-bucket-encryption \
  --bucket $BUCKET \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

# Block all public access
aws s3api put-public-access-block \
  --bucket $BUCKET \
  --public-access-block-configuration '{
    "BlockPublicAcls": true,
    "IgnorePublicAcls": true,
    "BlockPublicPolicy": true,
    "RestrictPublicBuckets": true
  }'

# Create DynamoDB lock table
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region $REGION

echo "State bucket: $BUCKET"
echo "Lock table: terraform-state-lock"
```

### Step 2: Configure Backend

Create `backend.tf`:
```hcl
terraform {
  backend "s3" {
    bucket         = "terraform-state-YOUR_ACCOUNT_ID"
    key            = "lab-01/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
```

### Step 3: Migrate State

```bash
# Initialize with the new backend
# Terraform will ask if you want to copy existing state
terraform init

# Confirm state was migrated
aws s3 ls s3://terraform-state-YOUR_ACCOUNT_ID/lab-01/

# Verify state locking works
terraform plan  # This acquires a lock
```

---

## Option B: Terraform Cloud Backend

### Step 1: Create Account and Organization

1. Go to [app.terraform.io](https://app.terraform.io)
2. Create a free account
3. Create an organization

### Step 2: Configure Cloud Backend

```hcl
terraform {
  cloud {
    organization = "your-org-name"

    workspaces {
      name = "lab-01-remote-backend"
    }
  }
}
```

### Step 3: Authenticate and Initialize

```bash
# Login (opens browser)
terraform login

# Initialize
terraform init

# Apply — runs remotely on Terraform Cloud!
terraform apply
```

---

## Step 4: Test State Locking

State locking prevents concurrent applies:

```bash
# Terminal 1: Start a long apply
terraform apply -auto-approve

# Terminal 2 (simultaneously): Try to acquire lock
terraform plan
# ERROR: Error acquiring the state lock
# Lock Info: ID: ... Owner: ... Created: ...
```

---

## Step 5: State Versioning

With S3 versioning enabled, you can view history:

```bash
# List all versions of the state file
aws s3api list-object-versions \
  --bucket terraform-state-YOUR_ACCOUNT_ID \
  --prefix lab-01/terraform.tfstate \
  --query 'Versions[].{VersionId:VersionId,LastModified:LastModified}'

# Download a specific version
aws s3api get-object \
  --bucket terraform-state-YOUR_ACCOUNT_ID \
  --key lab-01/terraform.tfstate \
  --version-id YOUR_VERSION_ID \
  previous_state.json
```

## ✅ Checklist

- [ ] S3 bucket created with versioning and encryption
- [ ] DynamoDB lock table created
- [ ] State migrated to remote backend
- [ ] State locking verified
- [ ] State versioning demonstrated
