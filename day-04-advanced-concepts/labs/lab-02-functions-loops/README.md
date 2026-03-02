# Lab 02 — For Expressions, Count vs For_each, and Lifecycle

**Duration:** ~45 minutes
**Difficulty:** Advanced

---

## Objectives
- Master `count` vs `for_each` with concrete examples
- Write complex `for` expressions
- Use `lifecycle` rules
- Practice importing existing resources

---

## Part 1: Count vs For_each — The Difference

```hcl
# APPROACH A: Using count
resource "aws_iam_user" "count_users" {
  count = 3
  name  = "user-${count.index}"
}
# References: aws_iam_user.count_users[0], [1], [2]

# APPROACH B: Using for_each
resource "aws_iam_user" "foreach_users" {
  for_each = toset(["alice", "bob", "charlie"])
  name     = each.key
}
# References: aws_iam_user.foreach_users["alice"], etc.
```

**Experiment:**
1. Apply with 3 users (count) or ["alice", "bob", "charlie"] (for_each)
2. Remove the middle item (index 1 or "bob")
3. Run `terraform plan` and compare the difference!

With `count`: removing index 1 causes indices 1 and 2 to shift — bob AND charlie get recreated.
With `for_each`: removing "bob" only deletes bob. Alice and charlie are untouched.

---

## Part 2: Complex For Expressions

```hcl
locals {
  # Input data
  servers = [
    { name = "web-1",  role = "web",  az = "us-east-1a" },
    { name = "web-2",  role = "web",  az = "us-east-1b" },
    { name = "db-1",   role = "db",   az = "us-east-1a" },
    { name = "cache-1",role = "cache",az = "us-east-1a" },
  ]

  # Group by role
  by_role = {
    for server in local.servers :
    server.role => server...  # "..." = group multiple values with same key
  }
  # Result: { web = [{...}, {...}], db = [{...}], cache = [{...}] }

  # Flatten a map of lists
  all_server_names = flatten([
    for role, servers in local.by_role :
    [for s in servers : "${role}/${s.name}"]
  ])
  # Result: ["web/web-1", "web/web-2", "db/db-1", "cache/cache-1"]

  # Create a map keyed by name
  server_map = { for s in local.servers : s.name => s }
  # Result: { "web-1" = {...}, "web-2" = {...}, ... }

  # Filter and transform
  web_server_azs = [
    for s in local.servers :
    s.az
    if s.role == "web"
  ]
  # Result: ["us-east-1a", "us-east-1b"]

  # Create a lookup map
  az_to_servers = {
    for az in distinct([for s in local.servers : s.az]) :
    az => [for s in local.servers : s.name if s.az == az]
  }
  # Result: { "us-east-1a" = ["web-1", "db-1", "cache-1"], "us-east-1b" = ["web-2"] }
}

output "complex_transformations" {
  value = {
    by_role      = local.by_role
    all_names    = local.all_server_names
    web_azs      = local.web_server_azs
    az_to_servers = local.az_to_servers
  }
}
```

---

## Part 3: Lifecycle Rules

```hcl
resource "aws_s3_bucket" "critical_data" {
  bucket = "my-critical-data-bucket-${data.aws_caller_identity.current.account_id}"

  lifecycle {
    # NEVER destroy this bucket (even with terraform destroy!)
    prevent_destroy = true

    # Ignore changes to these attributes after initial creation
    ignore_changes = [
      tags,  # Tags managed by another tool/process
    ]
  }
}

resource "aws_instance" "web" {
  ami           = data.aws_ami.latest.id
  instance_type = "t3.micro"

  lifecycle {
    # Create new instance before destroying old one
    # This means zero downtime during replacement
    create_before_destroy = true

    # Don't replace instance when AMI changes
    # (handle OS updates in-place with SSM instead)
    ignore_changes = [ami]
  }
}
```

---

## Part 4: Import Existing Resources

```bash
# First, create a resource manually (via CLI)
aws s3api create-bucket --bucket my-existing-bucket-$(date +%s) --region us-east-1

# Write the Terraform resource block for it
cat > import_test.tf << 'EOF'
resource "aws_s3_bucket" "imported" {
  bucket = "my-existing-bucket-TIMESTAMP"
}
EOF

# Import it
terraform import aws_s3_bucket.imported my-existing-bucket-TIMESTAMP

# Check the plan — should show minimal differences
terraform plan
```

**Modern way (Terraform 1.5+): Import blocks**
```hcl
# No CLI command needed — Terraform handles it in apply
import {
  to = aws_s3_bucket.imported
  id = "my-existing-bucket-name"
}

resource "aws_s3_bucket" "imported" {
  bucket = "my-existing-bucket-name"
}
```

---

## ✅ Checklist

- [ ] Observed count vs for_each behavior difference
- [ ] Written at least 3 different `for` expressions
- [ ] Applied lifecycle rules to resources
- [ ] Successfully imported a manually created resource
