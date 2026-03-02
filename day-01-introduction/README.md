# Day 1: Introduction to Terraform & Infrastructure as Code

## 🎯 Learning Objectives

By the end of Day 1, you will:
- Understand what Infrastructure as Code (IaC) is and why it matters
- Know the difference between Terraform, Ansible, CloudFormation, and Pulumi
- Have Terraform installed and working on your machine
- Understand the HCL (HashiCorp Configuration Language) syntax
- Execute your first `terraform init`, `plan`, `apply`, and `destroy`

---

## 📖 Theory (45 minutes)

### What is Infrastructure as Code?

Infrastructure as Code (IaC) means managing and provisioning infrastructure through **machine-readable configuration files** instead of manual processes or interactive tools.

**Without IaC (Old Way):**
- Log into AWS Console
- Click through menus to create a server
- Hard to reproduce exactly
- No history of changes
- Easy to make mistakes
- Difficult to scale

**With IaC (New Way):**
- Write a config file describing your infrastructure
- Check it into version control (Git)
- Review changes before applying
- Reproduce infrastructure reliably
- Destroy and recreate at will

### Why Terraform?

| Tool | By | Language | Cloud | State |
|------|-----|----------|-------|-------|
| **Terraform** | HashiCorp | HCL / JSON | Multi-cloud | Yes |
| CloudFormation | AWS | JSON / YAML | AWS only | Yes |
| Pulumi | Pulumi | Python, JS, Go | Multi-cloud | Yes |
| Ansible | Red Hat | YAML | Multi-cloud | No |
| ARM Templates | Microsoft | JSON | Azure only | No |

**Terraform wins because:**
- Works with 3000+ providers (AWS, GCP, Azure, Kubernetes, GitHub, Datadog...)
- Declarative language (you describe the end state, not the steps)
- Huge community and registry of modules
- Industry standard for multi-cloud IaC

### How Terraform Works

```
Write (.tf files)  →  Plan (preview)  →  Apply (create)  →  Destroy (teardown)
```

Terraform uses a **state file** (`terraform.tfstate`) to track what resources it has created. This is how it knows what exists vs. what needs to change.

### Core Concepts

**1. Provider**
A plugin that talks to a cloud/service API.
```hcl
provider "aws" {
  region = "us-east-1"
}
```

**2. Resource**
A piece of infrastructure you want to create.
```hcl
resource "aws_instance" "web" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t2.micro"
}
```

**3. Data Source**
Read existing infrastructure (don't create, just read).
```hcl
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
}
```

**4. Variables**
Make configurations reusable.
```hcl
variable "instance_type" {
  default = "t2.micro"
}
```

**5. Output**
Values to display after apply.
```hcl
output "instance_ip" {
  value = aws_instance.web.public_ip
}
```

### HCL Syntax Basics

```hcl
# This is a comment

# Block syntax:  BLOCK_TYPE "TYPE" "NAME" { ... }
resource "aws_instance" "my_server" {
  ami           = "ami-12345"       # string
  instance_type = "t2.micro"       # string

  count = 3                         # number

  tags = {                          # map
    Name = "web-server"
    Env  = "production"
  }

  security_groups = ["web", "ssh"]  # list
}

# Reference another resource:
# resource_type.resource_name.attribute
# Example: aws_instance.my_server.public_ip
```

### Terraform Workflow

```bash
# Step 1: Initialize — downloads providers and modules
terraform init

# Step 2: Format — fixes code style
terraform fmt

# Step 3: Validate — checks syntax
terraform validate

# Step 4: Plan — shows what will change (dry run)
terraform plan

# Step 5: Apply — actually creates resources
terraform apply

# Step 6: Destroy — removes all resources
terraform destroy
```

---

## 🧪 Labs

### [Lab 01 — Install & Verify Terraform](./labs/lab-01-installation/)
Install Terraform, verify the installation, explore the CLI.

### [Lab 02 — Your First Terraform Config](./labs/lab-02-first-config/)
Write your first `.tf` file using the `local` provider (no cloud account needed).

---

## ✅ Tasks

See [tasks/README.md](./tasks/README.md) for today's practice exercises.

---

## 🏗️ Day 1 Project

See [project/README.md](./project/README.md) — Build a local file management system with Terraform.

---

## 🔑 Key Takeaways

- IaC lets you manage infrastructure like software code
- Terraform is declarative — describe the end state, not the steps
- Core workflow: `init` → `fmt` → `validate` → `plan` → `apply` → `destroy`
- State file tracks what Terraform has created
- Resources reference each other using `type.name.attribute`

---

## 📚 Further Reading

- [What is Terraform?](https://developer.hashicorp.com/terraform/intro)
- [Terraform Language Docs](https://developer.hashicorp.com/terraform/language)
- [Why IaC?](https://developer.hashicorp.com/terraform/intro/core-workflow)

---

## ➡️ Next: [Day 2 — Providers, Variables & State](../day-02-core-concepts/)
