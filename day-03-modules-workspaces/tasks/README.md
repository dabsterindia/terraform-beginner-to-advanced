# Day 3 — Tasks & Practice Exercises

---

## Task 1: Module from Registry ⭐

Use the official `terraform-aws-modules/s3-bucket/aws` module to create an S3 bucket with:
- Versioning enabled
- Server-side encryption
- Public access blocked

```hcl
module "s3_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "~> 3.0"

  bucket = "my-unique-bucket-name-12345"
  # ... add required inputs
}
```

Check the module's README on registry.terraform.io for required/optional inputs.

---

## Task 2: Module Composition ⭐⭐

Create a `webserver` module that internally calls two other modules:
1. A `security_group` module (from Lab 01)
2. An EC2 instance using the SG from module #1

The `webserver` module should accept:
- `name`
- `vpc_id`
- `instance_type`
- `your_ip` (for SSH)

And output:
- `instance_id`
- `public_ip`
- `security_group_id`

---

## Task 3: Remote State Setup ⭐⭐⭐

Set up a remote state backend:

1. Create an S3 bucket for state storage (manually via CLI or a bootstrap Terraform config)
2. Create a DynamoDB table for state locking
3. Configure `backend "s3"` in a Terraform project
4. Run `terraform init` to migrate state to S3
5. Verify state is in S3: `aws s3 ls s3://your-bucket/`

```bash
# Bootstrap resources (run this first without a backend)
aws s3api create-bucket \
  --bucket your-state-bucket-$(aws sts get-caller-identity --query Account --output text) \
  --region us-east-1

aws s3api put-bucket-versioning \
  --bucket your-state-bucket-... \
  --versioning-configuration Status=Enabled

aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

---

## Task 4: Module Versioning ⭐⭐

Create a Git repository locally and tag a "release" of your module:

```bash
cd modules/security_group
git init
git add .
git commit -m "v1.0.0: initial release"
git tag v1.0.0
```

Call the module using a Git source with version pinning:
```hcl
module "sg" {
  source = "git::file:///path/to/your/module?ref=v1.0.0"
}
```

---

## Task 5: Workspace Strategy Design ⭐⭐⭐

For a company with these environments:
- `dev` (1 small server, no backups, us-east-1)
- `qa` (2 small servers, daily backups, us-east-1)
- `prod` (5 large servers, hourly backups, multi-region: us-east-1 + eu-west-1)

Design and document (no code required):
1. Would you use workspaces or separate directories? Why?
2. How would you handle the multi-region requirement for prod?
3. How would you prevent accidental `terraform destroy` on prod?
4. How would you share the VPC ID between the networking and application Terraform configs?

Write your answers in `task-05-strategy.md`.

---

## ✅ Checklist

- [ ] Task 1: Registry module used
- [ ] Task 2: Module composition built
- [ ] Task 3: Remote state configured and verified
- [ ] Task 4: Module versioned via Git
- [ ] Task 5: Strategy design documented
