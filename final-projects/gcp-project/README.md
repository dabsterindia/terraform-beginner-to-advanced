# Final Project 2 — GCP GKE Kubernetes Platform

**Difficulty:** Advanced
**Estimated Deploy Time:** ~20 minutes
**Estimated Cost:** ~$0.25/hour while running

---

## Project Overview

Build a **production-grade Kubernetes platform** on Google Cloud Platform:

```
                    INTERNET
                        │
              [Cloud Load Balancer]
                        │
              [GKE Cluster (Autopilot)]
              ├── Node Pool (us-central1-a)
              ├── Node Pool (us-central1-b)
              └── Node Pool (us-central1-c)
                        │
              ┌─────────┴─────────┐
              │                   │
       [Cloud SQL (MySQL)]   [Cloud Storage]
       (Private IP only)     (Private)
              │
       [Cloud Armor (WAF)]
       [Cloud CDN]
       [Artifact Registry]
```

---

## Resources Created

| Resource | Purpose |
|----------|---------|
| VPC Network | Custom VPC for GKE |
| GKE Cluster | Kubernetes cluster (Standard mode) |
| Node Pool | Managed VM instances |
| Cloud SQL | MySQL 8.0 database |
| Cloud Storage | Application storage |
| Artifact Registry | Container image registry |
| Cloud NAT | Outbound internet for private nodes |
| VPC Peering | Private Cloud SQL access |
| IAM Service Accounts | GKE and SQL access |
| Secrets Manager | Database credentials |
| Cloud Armor | DDoS protection and WAF |

---

## Prerequisites

- GCP account with billing enabled
- `gcloud` CLI installed and authenticated
- Terraform >= 1.0

```bash
# Authenticate
gcloud auth application-default login

# Set project
gcloud config set project YOUR_PROJECT_ID

# Enable required APIs
gcloud services enable \
  container.googleapis.com \
  sqladmin.googleapis.com \
  artifactregistry.googleapis.com \
  secretmanager.googleapis.com \
  cloudresourcemanager.googleapis.com
```

---

## Files

| File | Description |
|------|-------------|
| `main.tf` | Provider config, locals, data sources |
| `vpc.tf` | VPC, subnets, Cloud NAT, Cloud Router |
| `gke.tf` | GKE cluster and node pools |
| `sql.tf` | Cloud SQL MySQL instance |
| `storage.tf` | Cloud Storage bucket |
| `iam.tf` | Service accounts and IAM bindings |
| `registry.tf` | Artifact Registry |
| `variables.tf` | All input variables |
| `outputs.tf` | Cluster info, endpoints, etc. |

---

## How to Deploy

```bash
cd final-projects/gcp-project/

# Copy and edit variables
cp terraform.tfvars.example terraform.tfvars
# Set your GCP project_id!

terraform init
terraform plan
terraform apply

# Get cluster credentials
gcloud container clusters get-credentials \
  $(terraform output -raw cluster_name) \
  --region $(terraform output -raw region)

# Verify cluster access
kubectl get nodes

# Deploy a test workload
kubectl run nginx --image=nginx --port=80
kubectl expose pod nginx --type=LoadBalancer --port=80

# DESTROY WHEN DONE
terraform destroy
```

---

## ⚠️ Cost Warning

| Resource | Approximate Cost |
|----------|-----------------|
| GKE Cluster (1 control plane) | Free (Autopilot) / ~$0.10/hr (Standard) |
| e2-medium nodes x2 | ~$0.067/hr each |
| Cloud SQL db-f1-micro | ~$0.026/hr |
| Cloud NAT | ~$0.045/hr |

**Estimated total: ~$0.25/hour**

---

## Learning Outcomes

- GKE cluster creation and configuration
- Private GKE with Cloud NAT for outbound traffic
- Cloud SQL with private IP (no public exposure)
- GCS buckets with lifecycle policies
- GCP IAM service accounts and workload identity
- Artifact Registry for container images
