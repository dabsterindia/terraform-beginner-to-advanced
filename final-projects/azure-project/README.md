# Final Project 3 — Azure AKS Kubernetes Platform

**Difficulty:** Advanced
**Estimated Deploy Time:** ~20 minutes
**Estimated Cost:** ~$0.20/hour while running

---

## Project Overview

Build a **production-grade AKS (Azure Kubernetes Service) platform** on Microsoft Azure:

```
                    INTERNET
                        │
              [Azure Front Door / CDN]
                        │
              [Application Gateway (WAF)]
                        │
              [AKS Cluster]
              ├── System Node Pool
              └── User Node Pool
                        │
              ┌─────────┴─────────┐
              │                   │
       [Azure SQL (PaaS)]   [Azure Blob Storage]
       (Private Endpoint)    (Private)
              │
       [Azure Container Registry]
       [Azure Key Vault]
       [Azure Monitor / Log Analytics]
```

---

## Resources Created

| Resource | Purpose |
|----------|---------|
| Resource Group | Container for all resources |
| Virtual Network | Custom VNet with subnets |
| AKS Cluster | Managed Kubernetes |
| Azure SQL Server | Managed SQL database |
| Azure SQL Database | Application database |
| Azure Blob Storage | Application storage |
| Azure Container Registry | Container image registry |
| Azure Key Vault | Secrets management |
| Log Analytics Workspace | Centralized logging |
| Managed Identity | Secure authentication |
| Private Endpoint | SQL private connectivity |

---

## Prerequisites

- Azure account with a subscription
- `az` CLI installed and authenticated
- Terraform >= 1.0

```bash
# Login
az login

# List subscriptions
az account list --output table

# Set subscription
az account set --subscription "YOUR_SUBSCRIPTION_ID"

# Verify
az account show
```

---

## Files

| File | Description |
|------|-------------|
| `main.tf` | Provider, resource group, locals |
| `network.tf` | VNet, subnets, NSGs |
| `aks.tf` | AKS cluster and node pools |
| `sql.tf` | Azure SQL server and database |
| `storage.tf` | Blob storage account |
| `acr.tf` | Azure Container Registry |
| `keyvault.tf` | Key Vault and secrets |
| `monitoring.tf` | Log Analytics, diagnostic settings |
| `variables.tf` | All inputs |
| `outputs.tf` | Connection strings, endpoints |

---

## How to Deploy

```bash
cd final-projects/azure-project/

# Copy and edit variables
cp terraform.tfvars.example terraform.tfvars

# Initialize
terraform init

# Preview
terraform plan

# Deploy (~20 minutes for AKS)
terraform apply

# Get AKS credentials
az aks get-credentials \
  --resource-group $(terraform output -raw resource_group_name) \
  --name $(terraform output -raw aks_cluster_name)

# Verify
kubectl get nodes

# DESTROY WHEN DONE
terraform destroy
```

---

## ⚠️ Cost Warning

| Resource | Approximate Cost |
|----------|-----------------|
| AKS (2x Standard_D2s_v3) | ~$0.096/hr each |
| Azure SQL Basic | ~$0.0067/hr |
| Azure Blob Storage | ~$0.018/GB/month |
| Container Registry Basic | ~$0.167/day |

**Estimated total: ~$0.20/hour**

---

## Learning Outcomes

- AKS cluster with system and user node pools
- Azure networking with subnets and NSGs
- Azure SQL with private endpoint
- Managed Identity for secure authentication
- Azure Container Registry integration with AKS
- Azure Key Vault for secrets
- Log Analytics for monitoring
