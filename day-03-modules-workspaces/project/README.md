# Day 3 Project — Complete VPC Module

**Duration:** ~90 minutes
**Difficulty:** Intermediate
**Requires:** AWS account

---

## Project Description

Build a **production-grade VPC module** that creates:
- VPC with custom CIDR
- Public subnets (one per AZ)
- Private subnets (one per AZ)
- Internet Gateway
- NAT Gateway (for private subnet internet access)
- Route tables
- Network ACLs

Then **use the module** to deploy a complete networking layer with outputs consumed by an EC2 deployment.

---

## Architecture

```
VPC (10.0.0.0/16)
├── Public Subnet AZ-a (10.0.1.0/24)   ──→ Internet Gateway ──→ Internet
├── Public Subnet AZ-b (10.0.2.0/24)   ──→ Internet Gateway ──→ Internet
├── Private Subnet AZ-a (10.0.11.0/24) ──→ NAT Gateway ──→ Internet
└── Private Subnet AZ-b (10.0.12.0/24) ──→ NAT Gateway ──→ Internet
```

---

## Module Structure

```
project/
├── main.tf                    ← Root: calls vpc module, creates EC2
├── variables.tf
├── outputs.tf
└── modules/
    └── vpc/
        ├── main.tf            ← VPC resources
        ├── variables.tf       ← Module inputs
        └── outputs.tf         ← Module outputs (vpc_id, subnet_ids, etc.)
```

---

## How to Use

```bash
cd day-03-modules-workspaces/project/

terraform init
terraform plan
terraform apply

# After apply, check the outputs
terraform output
terraform output vpc_id
terraform output public_subnet_ids

# Destroy when done (NAT Gateway costs money!)
terraform destroy
```

---

## ⚠️ Cost Warning

| Resource | Cost |
|----------|------|
| NAT Gateway | ~$0.045/hr + data transfer |
| VPC | Free |
| Subnets | Free |
| Internet Gateway | Free (data transfer charges apply) |

**Always destroy this project when done! NAT Gateway is not free tier.**

---

## Learning Outcomes

After completing this project you will:
- Have a reusable VPC module you can use in future projects
- Understand subnet calculations and CIDR notation
- Know the difference between public and private subnets
- Understand how NAT Gateway enables private subnet internet access
