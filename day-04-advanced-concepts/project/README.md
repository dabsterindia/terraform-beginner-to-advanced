# Day 4 Project — Auto-Scaling Web Tier

**Duration:** ~90 minutes
**Difficulty:** Advanced
**Requires:** AWS account

---

## Project Description

Build a **production-like auto-scaling web tier** using advanced Terraform features:

- Launch Template with dynamic block configuration
- Auto Scaling Group with multiple instance types
- Application Load Balancer with target groups
- CloudWatch alarms for scaling policies
- Dynamic security group rules from variables
- All configuration driven by variables and locals

---

## Architecture

```
Internet
    │
    ▼
[Application Load Balancer]
    │         │
    ▼         ▼
[Target Group - port 80]
    │
    ▼
[Auto Scaling Group]
├── EC2 Instance 1 (AZ-a)
├── EC2 Instance 2 (AZ-b)
└── EC2 Instance N (scales 1-10)

[CloudWatch Alarms] ──→ [Scaling Policies] ──→ [ASG]
```

---

## Advanced Features Used

| Feature | Where Used |
|---------|-----------|
| `for_each` | Security group rules, target group attachments |
| `dynamic` | Security group ingress rules, ASG mixed instances |
| `for` expressions | Computing subnet IDs, building tag maps |
| `lifecycle` | `create_before_destroy` on Launch Template |
| `count` | CloudWatch alarms |
| Functions | `jsonencode`, `merge`, `flatten`, `cidrsubnet` |
| Conditionals | Optional HTTPS listener, optional WAF |

---

## Files

| File | Description |
|------|-------------|
| `main.tf` | ALB, ASG, Launch Template |
| `variables.tf` | All configurable inputs |
| `outputs.tf` | ALB DNS, ASG name, etc. |
| `scaling.tf` | CloudWatch alarms + scaling policies |
| `security.tf` | Security groups with dynamic rules |

---

## How to Deploy

```bash
cd day-04-advanced-concepts/project/

# IMPORTANT: You need a VPC with subnets
# Either use the VPC from Day 3's project outputs, or use default VPC

terraform init
terraform plan
terraform apply

# Test the ALB
curl $(terraform output -raw alb_dns_name)

# Watch auto-scaling in action
# Generate load (in a separate terminal):
# ab -n 10000 -c 100 http://$(terraform output -raw alb_dns_name)/

# Destroy when done
terraform destroy
```

---

## ⚠️ Cost Warning

| Resource | Approximate Cost |
|----------|-----------------|
| ALB | ~$0.008/LCU-hour + $0.016/hour |
| EC2 t3.micro x 2 | ~$0.021/hour |
| CloudWatch metrics | Minimal |

**Destroy after use to avoid charges.**
