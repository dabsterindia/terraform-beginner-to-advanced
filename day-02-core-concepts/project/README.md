# Day 2 Project — Configurable EC2 Web Server

**Duration:** ~60 minutes
**Difficulty:** Beginner-Intermediate
**Requires:** AWS account (free tier eligible)

---

## Project Description

Deploy a **configurable EC2 web server** on AWS with:
- Dynamic variable-driven configuration
- Automatic AMI selection via data source
- Security group with configurable rules
- Elastic IP assignment
- User data script to install a web server
- Comprehensive outputs

This teaches the real-world pattern of making infrastructure **reusable** across environments.

---

## Architecture

```
Internet
    │
    ▼
[Elastic IP] ──→ [EC2 Instance (Amazon Linux)]
                        │
                        ├── [Security Group]
                        │    ├── Port 80 (HTTP) ← 0.0.0.0/0
                        │    ├── Port 443 (HTTPS) ← 0.0.0.0/0
                        │    └── Port 22 (SSH) ← your IP
                        │
                        └── [EBS Volume 20GB]
```

---

## Files

| File | Purpose |
|------|---------|
| `main.tf` | Core infrastructure resources |
| `variables.tf` | All configurable inputs |
| `outputs.tf` | Values exposed after apply |
| `terraform.tfvars.example` | Example variable values |

---

## How to Deploy

```bash
cd day-02-core-concepts/project/

# Get your public IP for SSH access
curl -s https://api.ipify.org

# Create your tfvars (don't commit this file)
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars to set your values

terraform init
terraform plan
terraform apply

# After apply, note the outputs:
# - instance_public_ip
# - web_url
# - ssh_command

# Test the web server
curl $(terraform output -raw web_url)

# SSH into the instance (if key pair is set up)
$(terraform output -raw ssh_command)

# IMPORTANT: Destroy when done
terraform destroy
```

---

## Customization

```hcl
# terraform.tfvars
project_name     = "my-webapp"
environment      = "dev"
instance_type    = "t3.micro"    # or "t3.small", "t3.medium"
your_ip          = "1.2.3.4/32"  # your public IP for SSH
key_pair_name    = ""            # leave empty to skip SSH key
install_nginx    = true
```

---

## Expected Outputs

```
Outputs:

account_id          = "123456789012"
ami_id              = "ami-0abcdef1234567890"
instance_id         = "i-0abc123def456"
instance_public_ip  = "54.123.45.67"
security_group_id   = "sg-0abc123"
ssh_command         = "ssh -i ~/.ssh/key.pem ec2-user@54.123.45.67"
web_url             = "http://54.123.45.67"
```

---

## 💰 Cost Information

| Resource | Free Tier | Cost if over |
|----------|-----------|-------------|
| EC2 t3.micro | 750 hrs/month | ~$0.0104/hr |
| Elastic IP | Free if attached | $0.005/hr if unattached |
| EBS 20GB | 30GB free | $0.10/GB/month |

**Always `terraform destroy` when done with labs!**
