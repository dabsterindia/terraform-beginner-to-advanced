# Lab 02 — Your First Terraform Configuration

**Duration:** ~30 minutes
**Difficulty:** Beginner
**No cloud account needed** — uses the `local` provider

---

## Objectives
- Write your first `.tf` configuration file
- Understand the `local` provider
- Run the full Terraform workflow: init → plan → apply → destroy
- Read the Terraform state file

---

## Overview

We'll use the `local` provider to create files on your local filesystem. This is perfect for learning Terraform without needing any cloud account.

---

## Step 1: Create Your Working Directory

```bash
mkdir ~/terraform-lab-02
cd ~/terraform-lab-02
```

Or work directly in this lab directory.

---

## Step 2: Write Your First Configuration

Create a file called `main.tf` with the following content:

```hcl
# main.tf

# Terraform block — configures Terraform itself
terraform {
  required_version = ">= 1.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# Resource: create a local file
resource "local_file" "hello" {
  content  = "Hello, Terraform! This file was created by Terraform."
  filename = "${path.module}/hello.txt"
}
```

Or use the `main.tf` file already in this directory.

---

## Step 3: Initialize Terraform

```bash
terraform init
```

**What happens:**
- Terraform reads `required_providers` in `main.tf`
- Downloads the `local` provider plugin to `.terraform/` directory
- Creates `.terraform.lock.hcl` (dependency lock file)

**Expected output:**
```
Initializing the backend...
Initializing provider plugins...
- Finding hashicorp/local versions matching "~> 2.4"...
- Installing hashicorp/local v2.4.x...

Terraform has been successfully initialized!
```

---

## Step 4: Format Your Code

```bash
terraform fmt
```

This formats your `.tf` files to the standard Terraform style. Always run this before committing code.

---

## Step 5: Validate Your Configuration

```bash
terraform validate
```

**Expected output:**
```
Success! The configuration is valid.
```

If you have a syntax error, Terraform will tell you exactly which line is wrong.

---

## Step 6: Plan — Preview Changes

```bash
terraform plan
```

**Expected output:**
```
Terraform will perform the following actions:

  # local_file.hello will be created
  + resource "local_file" "hello" {
      + content              = "Hello, Terraform! This file was created by Terraform."
      + filename             = "./hello.txt"
      + id                   = (known after apply)
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

The `+` means "will be created". Read the plan carefully before applying!

---

## Step 7: Apply — Create Resources

```bash
terraform apply
```

Terraform will show the plan again and ask for confirmation:
```
Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes
```

Type `yes` and press Enter.

**Expected output:**
```
local_file.hello: Creating...
local_file.hello: Creation complete after 0s [id=abc123...]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

**Verify the file was created:**
```bash
cat hello.txt
# Output: Hello, Terraform! This file was created by Terraform.
```

---

## Step 8: Explore the State File

```bash
# List resources tracked by state
terraform state list

# Show details of a resource in state
terraform state show local_file.hello

# View the raw state file (JSON)
cat terraform.tfstate
```

The state file is how Terraform remembers what it created. **Never manually edit this file!**

---

## Step 9: Make a Change

Edit `main.tf` to change the file content:

```hcl
resource "local_file" "hello" {
  content  = "Hello, Terraform! I just updated this file."
  filename = "${path.module}/hello.txt"
}
```

Now run plan again:
```bash
terraform plan
```

Notice how Terraform shows what will change:
```
  ~ resource "local_file" "hello" {
      ~ content = "Hello, Terraform! This file was created by Terraform." -> "Hello, Terraform! I just updated this file."
    }
```

Apply the change:
```bash
terraform apply
```

---

## Step 10: Destroy — Clean Up

```bash
terraform destroy
```

**Always destroy after practicing** to clean up resources.

```
Terraform will perform the following actions:

  # local_file.hello will be destroyed
  - resource "local_file" "hello" {

Plan: 0 to add, 0 to change, 1 to destroy.

Do you really want to destroy all resources?
  Enter a value: yes

Destroy complete! Resources: 1 destroyed.
```

---

## ✅ Lab Complete Checklist

- [ ] Created `main.tf` with a local file resource
- [ ] Successfully ran `terraform init`
- [ ] Ran `terraform plan` and understood the output
- [ ] Ran `terraform apply` and saw the file created
- [ ] Inspected `terraform.tfstate`
- [ ] Made a change and applied it
- [ ] Ran `terraform destroy`

---

## 🧠 Understanding What You Did

```
main.tf                    →  Your configuration (desired state)
terraform init             →  Downloads provider plugins
terraform plan             →  Compares desired state vs current state
terraform apply            →  Makes current state match desired state
terraform.tfstate          →  Records what Terraform created
terraform destroy          →  Removes all managed resources
```

---

## 🚀 Bonus Challenges

1. Create a second `local_file` resource that references the first one's content
2. Add a `local_sensitive_file` resource (check the local provider docs)
3. Try running `terraform apply` twice — notice it says "0 added" the second time (idempotency!)
