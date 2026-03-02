resource "google_storage_bucket" "app" {
  name          = "${local.name_prefix}-app-${random_id.suffix.hex}"
  location      = var.region
  project       = var.project_id
  force_destroy = !local.is_prod

  storage_class = local.is_prod ? "STANDARD" : "STANDARD"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = local.is_prod ? 90 : 30
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  lifecycle_rule {
    condition {
      age = local.is_prod ? 365 : 90
    }
    action {
      type = "Delete"
    }
  }

  uniform_bucket_level_access = true

  labels = {
    environment = var.environment
    managed-by  = "terraform"
  }
}

# Separate bucket for backups
resource "google_storage_bucket" "backups" {
  name          = "${local.name_prefix}-backups-${random_id.suffix.hex}"
  location      = var.region
  project       = var.project_id
  force_destroy = !local.is_prod

  storage_class = "COLDLINE"

  versioning {
    enabled = true
  }

  retention_policy {
    retention_period = local.is_prod ? 2592000 : 604800 # 30 days or 7 days
  }

  uniform_bucket_level_access = true

  labels = {
    environment = var.environment
    purpose     = "backups"
  }
}
