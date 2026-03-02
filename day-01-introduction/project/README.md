# Day 1 Project — Local File Management System

**Duration:** ~45 minutes
**Difficulty:** Beginner
**Provider:** `hashicorp/local` (no cloud account needed)

---

## Project Description

Build a **project scaffold generator** using Terraform. When applied, it creates a complete directory and file structure for a new web application project — the kind of boilerplate you might create manually every time you start a new project.

This simulates a real-world Terraform use case: **automating repetitive setup tasks**.

---

## Project Requirements

Your Terraform configuration must create the following file structure:

```
my-webapp/
├── README.md           (with project title and description)
├── .gitignore          (with common web dev ignores)
├── src/
│   ├── index.html      (basic HTML template)
│   └── app.js          (basic JS template)
├── config/
│   ├── dev.conf        (development config)
│   └── prod.conf       (production config)
└── docs/
    └── setup.md        (setup instructions)
```

---

## Files in This Directory

| File | Description |
|------|-------------|
| `main.tf` | Main Terraform configuration |
| `variables.tf` | Input variables for customization |
| `outputs.tf` | Output values |

---

## How to Use

```bash
# Navigate to this directory
cd day-01-introduction/project/

# Initialize Terraform
terraform init

# Preview what will be created
terraform plan

# Create the files
terraform apply

# Explore what was created
ls -la my-webapp/
cat my-webapp/README.md

# When done, clean up
terraform destroy
```

---

## Customize the Project

You can override the default variable values:

```bash
# Apply with custom project name
terraform apply -var="project_name=my-awesome-app" -var="author_name=YourName"
```

Or create a `terraform.tfvars` file:
```hcl
project_name = "my-awesome-app"
author_name  = "Your Name"
description  = "A cool web application"
```

---

## Expected Output After Apply

```
Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

author       = "Student"
files_created = [
  "./my-webapp/.gitignore",
  "./my-webapp/README.md",
  "./my-webapp/config/dev.conf",
  "./my-webapp/config/prod.conf",
  "./my-webapp/docs/setup.md",
  "./my-webapp/src/app.js",
  "./my-webapp/src/index.html",
]
project_name = "my-webapp"
```

---

## 🏆 Extension Challenges

1. **Add more environments:** Add a `staging.conf` alongside `dev.conf` and `prod.conf`
2. **Variable validation:** Add a `validation` block to ensure `project_name` contains only lowercase letters, numbers, and hyphens
3. **Dynamic content:** Make the HTML template include the project name in the `<title>` tag
4. **Count:** Use `count` to create multiple config files (dev, staging, prod) from a single resource block

---

## 📚 What You Practiced

- Terraform `required_providers` block
- Multiple `local_file` resources
- Input variables (`variable` block)
- Output values (`output` block)
- String interpolation (`"${var.name}"`)
- Heredoc strings (`<<-EOT ... EOT`)
- `path.module` built-in reference
