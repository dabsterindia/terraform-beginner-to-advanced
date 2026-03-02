# 🚀 Terraform: Absolute Beginner to Advanced — 5-Day Learning Course

[![Terraform](https://img.shields.io/badge/Terraform-1.x-purple?logo=terraform)](https://terraform.io)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![AWS](https://img.shields.io/badge/Cloud-AWS-orange?logo=amazonaws)](https://aws.amazon.com)
[![GCP](https://img.shields.io/badge/Cloud-GCP-blue?logo=googlecloud)](https://cloud.google.com)
[![Azure](https://img.shields.io/badge/Cloud-Azure-blue?logo=microsoftazure)](https://azure.microsoft.com)

> A structured, hands-on Terraform course from zero to production-ready infrastructure — with real-world labs, daily projects, and multi-cloud capstone projects.

---

## 📋 Course Overview

| Day | Topic | Level | Project |
|-----|-------|-------|---------|
| [Day 1](./day-01-introduction/) | Introduction to Terraform & IaC | Beginner | Local resource management |
| [Day 2](./day-02-core-concepts/) | Providers, Variables & State | Beginner | AWS EC2 with variables |
| [Day 3](./day-03-modules-workspaces/) | Modules, Workspaces & Remote State | Intermediate | Reusable VPC module |
| [Day 4](./day-04-advanced-concepts/) | Advanced HCL & Dynamic Infrastructure | Advanced | Auto-scaling web tier |
| [Day 5](./day-05-production-ready/) | Production Patterns & CI/CD | Advanced | Multi-env production setup |
| [AWS Project](./final-projects/aws-project/) | 3-Tier Web App on AWS | Capstone | Full AWS infrastructure |
| [GCP Project](./final-projects/gcp-project/) | GKE Platform on GCP | Capstone | Full GCP infrastructure |
| [Azure Project](./final-projects/azure-project/) | AKS Platform on Azure | Capstone | Full Azure infrastructure |

---

## 🎯 Prerequisites

- Basic understanding of cloud computing concepts
- A terminal / command-line interface
- An AWS account (free tier is sufficient for Days 1–4)
- Git installed on your machine
- A code editor (VS Code recommended)

### Optional (for Day 5 & Final Projects)
- GCP account (free tier)
- Azure account (free tier)
- GitHub account
- Terraform Cloud account (free)

---

## 🛠️ Quick Start

### 1. Install Terraform

```bash
# macOS (Homebrew)
brew tap hashicorp/tap
brew install hashicorp/tap/terraform

# Ubuntu/Debian
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform

# Windows (Chocolatey)
choco install terraform

# Verify
terraform version
```

### 2. Clone this Repository

```bash
git clone https://github.com/YOUR_USERNAME/terraform-beginner-to-advanced.git
cd terraform-beginner-to-advanced
```

### 3. Start with Day 1

```bash
cd day-01-introduction
cat README.md
```

---

## 📂 Repository Structure

```
terraform-beginner-to-advanced/
├── README.md                          # This file
├── .gitignore                         # Terraform gitignore
│
├── day-01-introduction/               # Day 1: Basics & First Config
│   ├── README.md                      # Day 1 lesson content
│   ├── labs/
│   │   ├── lab-01-installation/       # Install & verify Terraform
│   │   └── lab-02-first-config/       # Your first .tf file
│   ├── tasks/                         # Practice exercises
│   └── project/                       # Day 1 mini-project
│
├── day-02-core-concepts/              # Day 2: Providers, Variables, State
│   ├── README.md
│   ├── labs/
│   │   ├── lab-01-providers/
│   │   └── lab-02-variables-outputs/
│   ├── tasks/
│   └── project/
│
├── day-03-modules-workspaces/         # Day 3: Modules & Workspaces
│   ├── README.md
│   ├── labs/
│   │   ├── lab-01-creating-modules/
│   │   └── lab-02-workspaces/
│   ├── tasks/
│   └── project/
│
├── day-04-advanced-concepts/          # Day 4: Dynamic & Advanced HCL
│   ├── README.md
│   ├── labs/
│   │   ├── lab-01-dynamic-blocks/
│   │   └── lab-02-functions-loops/
│   ├── tasks/
│   └── project/
│
├── day-05-production-ready/           # Day 5: CI/CD & Best Practices
│   ├── README.md
│   ├── labs/
│   │   ├── lab-01-remote-backend/
│   │   └── lab-02-github-actions/
│   ├── tasks/
│   └── project/
│
└── final-projects/                    # Capstone Cloud Projects
    ├── aws-project/                   # AWS 3-tier web app
    ├── gcp-project/                   # GCP GKE platform
    └── azure-project/                 # Azure AKS platform
```

---

## 🔑 Key Terraform Commands

```bash
terraform init          # Initialize working directory
terraform fmt           # Format code
terraform validate      # Validate configuration
terraform plan          # Preview changes
terraform apply         # Apply changes
terraform destroy       # Destroy resources
terraform state list    # List state resources
terraform output        # Show output values
terraform workspace     # Manage workspaces
terraform import        # Import existing resources
```

---

## 📚 Learning Resources

- [Terraform Official Docs](https://developer.hashicorp.com/terraform/docs)
- [Terraform Registry](https://registry.terraform.io)
- [HashiCorp Learn](https://developer.hashicorp.com/terraform/tutorials)
- [AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [GCP Provider Docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [Azure Provider Docs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

---

## ⚠️ Cost Warning

Labs in Days 1–4 use AWS free tier resources. Final projects create billable resources. Always run `terraform destroy` after completing labs to avoid unexpected charges.

---

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to add labs, fix typos, or improve content.

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.
