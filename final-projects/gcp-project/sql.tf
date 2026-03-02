resource "google_sql_database_instance" "main" {
  name             = "${local.name_prefix}-db-${random_id.suffix.hex}"
  database_version = "MYSQL_8_0"
  region           = var.region
  project          = var.project_id

  deletion_protection = local.is_prod

  settings {
    tier              = var.db_tier
    availability_type = local.is_prod ? "REGIONAL" : "ZONAL"
    disk_autoresize   = true
    disk_size         = 10
    disk_type         = "PD_SSD"

    backup_configuration {
      enabled                        = true
      binary_log_enabled             = true
      start_time                     = "03:00"
      transaction_log_retention_days = local.is_prod ? 7 : 1

      backup_retention_settings {
        retained_backups = local.is_prod ? 30 : 7
      }
    }

    ip_configuration {
      ipv4_enabled    = false  # No public IP!
      private_network = google_compute_network.main.id
      require_ssl     = true
    }

    maintenance_window {
      day          = 7  # Sunday
      hour         = 4
      update_track = "stable"
    }

    database_flags {
      name  = "max_connections"
      value = "100"
    }
  }

  depends_on = [google_service_networking_connection.sql]
}

resource "google_sql_database" "app" {
  name     = replace(var.project_name, "-", "_")
  instance = google_sql_database_instance.main.name
  project  = var.project_id
}

resource "google_sql_user" "app" {
  name     = "appuser"
  instance = google_sql_database_instance.main.name
  password = random_password.db.result
  project  = var.project_id
}

# Store credentials in Secret Manager
resource "google_secret_manager_secret" "db_password" {
  secret_id = "${local.name_prefix}-db-password"
  project   = var.project_id

  replication {
    auto {}
  }

  depends_on = [google_project_service.apis]
}

resource "google_secret_manager_secret_version" "db_password" {
  secret      = google_secret_manager_secret.db_password.id
  secret_data = random_password.db.result
}
