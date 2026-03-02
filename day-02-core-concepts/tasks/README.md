# Day 2 — Tasks & Practice Exercises

---

## Task 1: Variable Types Practice ⭐

Create a Terraform config with these variables and verify they work:

```hcl
variable "server_config" {
  type = object({
    name          = string
    instance_type = string
    disk_size_gb  = number
    is_spot       = bool
    tags          = map(string)
  })
  default = {
    name          = "web-server"
    instance_type = "t3.micro"
    disk_size_gb  = 20
    is_spot       = false
    tags          = { team = "backend" }
  }
}
```

Use this variable to create output values that display each field individually.

---

## Task 2: Locals Computation ⭐⭐

Given these variables:
- `environment` = "prod"
- `region` = "us-east-1"
- `app_name` = "paymentservice"

Create locals that compute:
1. `resource_prefix` = "paymentservice-prod-us-east-1"
2. `backup_retention_days` = 30 if prod, 7 otherwise
3. `multi_az` = true if prod, false otherwise
4. `domain` = "paymentservice.prod.example.com" (prod) or "paymentservice.dev.example.com" (dev/staging)

---

## Task 3: Data Sources Research ⭐⭐

Using only data sources (no resource creation), write a config that outputs:
1. Your AWS account ID
2. Your current IAM user ARN
3. All availability zone names in `eu-west-1`
4. The latest Amazon Linux 2023 AMI ID

Run `terraform apply` (no resources created, just data lookups) and verify the outputs.

---

## Task 4: State Manipulation ⭐⭐⭐

1. Create a `local_file` resource named `file_a`
2. Apply it
3. **Without changing main.tf**, rename it in state to `file_b`:
   ```bash
   terraform state mv local_file.file_a local_file.file_b
   ```
4. Update `main.tf` to use `local_file.file_b`
5. Run `terraform plan` — it should show no changes

**Question:** What happens if you rename in `main.tf` but NOT in state?

---

## Task 5: Sensitive Variables ⭐⭐⭐

1. Create a variable called `db_password` with `sensitive = true`
2. Set it via environment variable: `export TF_VAR_db_password="super-secret-123"`
3. Create a `local_file` resource that writes a config file containing the password
4. Create an output that shows the password

**Observe:**
- Does `terraform plan` show the password?
- Does `terraform apply` show the password in outputs?
- Is the password visible in `terraform.tfstate`? (use `cat terraform.tfstate`)

**What security lesson does this teach?**

---

## Task 6: Provider Aliases ⭐⭐⭐

Configure two AWS providers — one for `us-east-1` and one for `eu-west-1` — using provider **aliases**:

```hcl
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "eu"
  region = "eu-west-1"
}
```

Create an S3 bucket in each region by specifying `provider = aws.eu` on the EU bucket.

**Hint:** Use `data.aws_caller_identity.current.account_id` to ensure unique bucket names.

---

## ✅ Completion Checklist

- [ ] Task 1: Object variable with individual outputs
- [ ] Task 2: Locals with conditional values
- [ ] Task 3: Data-source-only plan
- [ ] Task 4: State manipulation with `terraform state mv`
- [ ] Task 5: Sensitive variable behavior explored
- [ ] Task 6: Multi-provider with aliases

---

## 📝 Self-Assessment Questions

1. What is the difference between `variable`, `local`, and `output`?
2. What are the 6 ways to set a variable value?
3. Why does marking a variable `sensitive = true` not fully secure it?
4. What is the difference between a data source and a resource?
5. When would you use `count` vs `for_each`?
