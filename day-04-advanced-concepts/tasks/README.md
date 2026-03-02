# Day 4 — Tasks & Practice Exercises

---

## Task 1: Subnet Calculator ⭐⭐

Using CIDR functions, write a local that:
1. Takes a single VPC CIDR (e.g., `"10.0.0.0/16"`)
2. Computes 4 public subnets (`/24`)
3. Computes 4 private subnets (`/24`)
4. Outputs them as two separate lists

```hcl
locals {
  vpc_cidr        = "10.0.0.0/16"
  public_subnets  = [for i in range(4) : cidrsubnet(local.vpc_cidr, 8, i)]
  private_subnets = [for i in range(4) : cidrsubnet(local.vpc_cidr, 8, i + 10)]
}
```

Extend this to also compute the host range for each subnet using `cidrhost`.

---

## Task 2: IAM Policy Generator ⭐⭐

Create a local that generates an IAM policy JSON from a variable:

```hcl
variable "s3_buckets" {
  default = ["bucket-a", "bucket-b", "bucket-c"]
}

# Generate a policy that grants GetObject on all bucket ARNs
locals {
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:ListBucket"]
        Resource = flatten([
          for bucket in var.s3_buckets : [
            "arn:aws:s3:::${bucket}",
            "arn:aws:s3:::${bucket}/*"
          ]
        ])
      }
    ]
  })
}
```

Create an `aws_iam_policy` resource using this generated policy.

---

## Task 3: Dynamic EBS Volumes ⭐⭐⭐

Create an EC2 instance with a variable number of EBS volumes attached using `dynamic` blocks:

```hcl
variable "extra_volumes" {
  type = list(object({
    device_name = string
    size        = number
    type        = string
  }))
  default = [
    { device_name = "/dev/sdf", size = 50,  type = "gp3" },
    { device_name = "/dev/sdg", size = 100, type = "gp3" },
  ]
}

resource "aws_instance" "with_volumes" {
  # ...
  dynamic "ebs_block_device" {
    for_each = var.extra_volumes
    content {
      device_name = ebs_block_device.value.device_name
      volume_size = ebs_block_device.value.size
      volume_type = ebs_block_device.value.type
      encrypted   = true
    }
  }
}
```

---

## Task 4: Moved Block Refactoring ⭐⭐⭐

1. Create an EC2 instance with the old count pattern:
   ```hcl
   resource "aws_instance" "web" {
     count = 1
     # ...
   }
   ```
2. Apply it
3. Refactor to use `for_each` WITHOUT destroying the instance:
   ```hcl
   moved {
     from = aws_instance.web[0]
     to   = aws_instance.web["primary"]
   }

   resource "aws_instance" "web" {
     for_each = { primary = "t3.micro" }
     # ...
   }
   ```
4. Run `terraform plan` — it should show "0 to add, 0 to change, 0 to destroy"

---

## Task 5: Complex Data Transformation ⭐⭐⭐

Given this input:
```hcl
variable "app_config" {
  default = {
    frontend = {
      port     = 3000
      replicas = 2
      env      = "prod"
    }
    backend = {
      port     = 8080
      replicas = 3
      env      = "prod"
    }
    database = {
      port     = 5432
      replicas = 1
      env      = "prod"
    }
  }
}
```

Write `for` expressions to compute:
1. A map of `service_name → port` (just ports)
2. A list of security group rules (one per service port)
3. Total replica count across all services
4. A filtered map containing only services with `replicas > 1`

---

## ✅ Checklist

- [ ] Task 1: Subnet calculator with cidrsubnet
- [ ] Task 2: IAM policy generator with jsonencode + for
- [ ] Task 3: Dynamic EBS volumes
- [ ] Task 4: Moved block refactoring
- [ ] Task 5: Complex data transformation
