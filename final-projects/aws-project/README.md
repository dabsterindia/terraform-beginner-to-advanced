# Final Project 1 — AWS 3-Tier Web Application

**Difficulty:** Advanced
**Estimated Deploy Time:** ~15 minutes
**Estimated Cost:** ~$0.20/hour while running

---

## Project Overview

Build a **production-grade 3-tier web application** on AWS:

```
                    INTERNET
                        │
                 [Route 53 (DNS)]
                        │
                 [CloudFront (CDN)]
                        │
              [Application Load Balancer]
              /           │             \
             /            │              \
     [Web EC2 AZ-a]  [Web EC2 AZ-b]  [Web EC2 AZ-c]
       (ASG)           (ASG)           (ASG)
             \            │              /
              \           │             /
              [Internal Load Balancer]
                          │
              [App EC2 AZ-a]  [App EC2 AZ-b]
               (Private)       (Private)
                          │
              ┌───────────┴────────────┐
              │                        │
       [RDS Primary]           [RDS Read Replica]
       (Multi-AZ)               (Optional)
              │
       [S3 Bucket]
       (Static assets, logs, backups)
```

---

## Resources Created

| Resource | Purpose | Count |
|----------|---------|-------|
| VPC | Network isolation | 1 |
| Public Subnets | Web tier, ALB | 3 (one per AZ) |
| Private Subnets | App tier, RDS | 3 (one per AZ) |
| Internet Gateway | Public internet access | 1 |
| NAT Gateway | Private subnet internet | 1 (or 3 for HA) |
| Application Load Balancer | Web traffic distribution | 1 |
| EC2 (ASG) | Web servers | 2-6 |
| RDS MySQL (Multi-AZ) | Database | 1 primary + 1 standby |
| S3 Bucket | Static assets & logs | 2 |
| CloudFront | CDN + edge caching | 1 |
| Route 53 | DNS (optional) | 1 zone |
| ACM Certificate | HTTPS | 1 |
| Security Groups | Network access control | 4 |
| IAM Roles | EC2 permissions | 2 |

---

## Files

| File | Description |
|------|-------------|
| `main.tf` | Provider config and data sources |
| `vpc.tf` | VPC, subnets, gateways, route tables |
| `security_groups.tf` | All security group definitions |
| `ec2_asg.tf` | Launch Template, Auto Scaling Group |
| `alb.tf` | Application Load Balancer |
| `rds.tf` | RDS MySQL database |
| `s3.tf` | S3 buckets for assets and logs |
| `cloudfront.tf` | CloudFront distribution |
| `iam.tf` | IAM roles and policies |
| `variables.tf` | All input variables |
| `outputs.tf` | Important output values |
| `terraform.tfvars.example` | Example configuration |

---

## Prerequisites

- AWS account with sufficient IAM permissions
- AWS CLI configured
- Terraform >= 1.0

---

## Quick Start

```bash
cd final-projects/aws-project/

# Copy and edit variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# Initialize
terraform init

# Preview all resources (110+ resources!)
terraform plan

# Deploy (takes ~15 minutes for RDS)
terraform apply

# Get the application URL
terraform output app_url

# DESTROY WHEN DONE (saves money!)
terraform destroy
```

---

## ⚠️ Cost Warning

This project creates PAID resources:
- RDS Multi-AZ: ~$0.096/hour (db.t3.micro)
- NAT Gateway: ~$0.045/hour
- ALB: ~$0.016/hour
- EC2 t3.micro x2: ~$0.021/hour
- CloudFront: pay per request

**Estimated total: ~$0.20-0.30/hour**

Always run `terraform destroy` after learning!

---

## Learning Outcomes

- Multi-AZ high availability architecture
- 3-tier separation (web, app, database)
- Security group chaining (ALB → EC2 → RDS)
- CloudFront + S3 static hosting
- RDS Multi-AZ with automated backups
- IAM roles for EC2 with least privilege
- Complete AWS networking from scratch
