# Lab 01 — Install & Verify Terraform

**Duration:** ~20 minutes
**Difficulty:** Beginner
**No cloud account needed**

---

## Objectives
- Install Terraform on your operating system
- Verify the installation
- Explore the Terraform CLI help system
- Understand the Terraform binary structure

---

## Step 1: Install Terraform

### macOS

```bash
# Option A: Homebrew (recommended)
brew tap hashicorp/tap
brew install hashicorp/tap/terraform

# Option B: Manual
# Download from https://releases.hashicorp.com/terraform/
# Unzip and move to /usr/local/bin/terraform
```

### Ubuntu/Debian Linux

```bash
# Add HashiCorp GPG key
wget -O- https://apt.releases.hashicorp.com/gpg | \
  sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

# Add repository
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] \
  https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
  sudo tee /etc/apt/sources.list.d/hashicorp.list

# Install
sudo apt-get update && sudo apt-get install terraform
```

### Windows

```powershell
# Option A: Chocolatey
choco install terraform

# Option B: Winget
winget install HashiCorp.Terraform

# Option C: Manual
# Download zip from https://releases.hashicorp.com/terraform/
# Extract and add to PATH
```

---

## Step 2: Verify Installation

```bash
# Check version
terraform version
```

**Expected output:**
```
Terraform v1.x.x
on darwin_amd64   # (or linux_amd64 or windows_amd64)
```

---

## Step 3: Explore the CLI

```bash
# Main help
terraform --help

# Help for a specific command
terraform plan --help
terraform apply --help
terraform init --help
```

**Try these commands and note what each does:**

```bash
terraform version      # Show version info
terraform help         # General help
terraform fmt --help   # Formatting help
terraform state --help # State management help
```

---

## Step 4: Set Up VS Code (Optional but Recommended)

1. Install [VS Code](https://code.visualstudio.com/)
2. Install the **HashiCorp Terraform** extension:
   - Open VS Code
   - Press `Ctrl+Shift+X` (Extensions)
   - Search "HashiCorp Terraform"
   - Install

The extension provides:
- Syntax highlighting
- Auto-completion
- Format on save
- Error highlighting

---

## ✅ Lab Complete Checklist

- [ ] `terraform version` shows a version number
- [ ] `terraform --help` shows available commands
- [ ] (Optional) VS Code Terraform extension installed

---

## 🔍 Explore Further

```bash
# List all available commands
terraform

# View version in JSON format
terraform version -json
```

**Question to think about:** What would happen if two team members run `terraform apply` at the same time on the same state file? (You'll learn the answer in Day 3!)
