resource "aws_db_instance" "main" {
  identifier = "${local.name_prefix}-db"

  # Engine
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = var.db_instance_class

  # Storage
  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  # Database
  db_name  = replace(var.project_name, "-", "_")
  username = "admin"
  password = random_password.db.result

  # Network
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  # Availability
  multi_az = local.is_prod

  # Backups
  backup_retention_period = local.is_prod ? 30 : 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "Mon:04:00-Mon:05:00"

  # Monitoring
  monitoring_interval = local.is_prod ? 60 : 0
  monitoring_role_arn = local.is_prod ? aws_iam_role.rds_monitoring[0].arn : null

  # Protection
  deletion_protection = local.is_prod
  skip_final_snapshot = !local.is_prod

  final_snapshot_identifier = local.is_prod ? "${local.name_prefix}-final-snapshot" : null

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-db" })
}

# Enhanced monitoring role for prod
resource "aws_iam_role" "rds_monitoring" {
  count = local.is_prod ? 1 : 0

  name = "${local.name_prefix}-rds-monitoring"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "monitoring.rds.amazonaws.com" }
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  count      = local.is_prod ? 1 : 0
  role       = aws_iam_role.rds_monitoring[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# Store DB password in Secrets Manager
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${local.name_prefix}/db/password"
  recovery_window_in_days = local.is_prod ? 30 : 0

  tags = local.common_tags
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.db.result
    endpoint = aws_db_instance.main.endpoint
    dbname   = aws_db_instance.main.db_name
  })
}
