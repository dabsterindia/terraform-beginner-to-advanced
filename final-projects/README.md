# Final Projects — Multi-Cloud Capstone

After completing the 5-day course, these three projects put everything together on real cloud platforms.

---

## 📋 Project Overview

| Project | Cloud | Key Services | Difficulty |
|---------|-------|-------------|------------|
| [AWS Project](./aws-project/) | Amazon Web Services | VPC, ALB, ASG, RDS, S3, CloudFront | Advanced |
| [GCP Project](./gcp-project/) | Google Cloud Platform | GKE, Cloud SQL, GCS, Artifact Registry | Advanced |
| [Azure Project](./azure-project/) | Microsoft Azure | AKS, Azure SQL, Blob Storage, ACR, Key Vault | Advanced |

---

## 🎯 Prerequisites for Final Projects

You should have completed all 5 days before attempting these. You need:
- AWS account (for AWS project)
- GCP account with billing enabled (for GCP project)
- Azure account with a subscription (for Azure project)
- Understanding of: modules, workspaces, remote state, advanced HCL

---

## 🔑 Concepts Reinforced

All three projects demonstrate:
- **Multi-tier architecture** (web, app, database separation)
- **Security best practices** (private subnets, no public DB, encrypted storage)
- **IAM least privilege** (cloud-specific service accounts/identities)
- **Secret management** (AWS Secrets Manager / GCP Secret Manager / Azure Key Vault)
- **Monitoring** (cloud-native logging and metrics)
- **High availability** (multi-AZ/multi-zone deployments)
- **Cost optimization** (lifecycle policies, auto-scaling)

---

## ⚠️ Cost Warning

All three projects create **billable resources**. Always destroy after use:
```bash
terraform destroy
```

Estimated costs while running:
- AWS: ~$0.20-0.30/hour
- GCP: ~$0.25/hour
- Azure: ~$0.20/hour

---

## 🚀 Suggested Order

1. Start with the **AWS project** (most familiar for beginners)
2. Then **GCP project** (introduces Kubernetes)
3. Finally **Azure project** (most enterprise features)

Or do them in parallel if you have all three accounts!
