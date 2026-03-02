variable "project_name" {
  description = "Project name prefix for all resources"
  type        = string
  default     = "tf-azure-project"

  validation {
    condition     = length(var.project_name) <= 20
    error_message = "Project name must be 20 characters or less."
  }
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "East US"
}

variable "vnet_cidr" {
  description = "Virtual network CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "kubernetes_version" {
  description = "Kubernetes version for AKS"
  type        = string
  default     = "1.28"
}

variable "system_node_vm_size" {
  description = "VM size for system node pool"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "user_node_vm_size" {
  description = "VM size for user node pool"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "user_min_count" {
  description = "Minimum nodes in user pool"
  type        = number
  default     = 1
}

variable "user_max_count" {
  description = "Maximum nodes in user pool"
  type        = number
  default     = 5
}

variable "geo_replication_location" {
  description = "Secondary region for ACR geo-replication (prod only)"
  type        = string
  default     = "West US"
}
