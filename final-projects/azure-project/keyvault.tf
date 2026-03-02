resource "azurerm_key_vault" "main" {
  name                        = "${local.name_prefix}-kv-${random_string.suffix.result}"
  resource_group_name         = azurerm_resource_group.main.name
  location                    = azurerm_resource_group.main.location
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  soft_delete_retention_days  = local.is_prod ? 90 : 7
  purge_protection_enabled    = local.is_prod
  enable_rbac_authorization   = true

  network_acls {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }

  tags = azurerm_resource_group.main.tags
}

# Allow current user/SP to manage secrets
resource "azurerm_role_assignment" "kv_admin" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Allow AKS to read secrets
resource "azurerm_role_assignment" "kv_aks_reader" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.aks.principal_id
}

# Store SQL password in Key Vault
resource "azurerm_key_vault_secret" "sql_password" {
  name         = "sql-admin-password"
  value        = random_password.sql.result
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_role_assignment.kv_admin]
}

resource "azurerm_key_vault_secret" "sql_connection" {
  name = "sql-connection-string"
  value = "Server=${azurerm_mssql_server.main.fully_qualified_domain_name};Database=${azurerm_mssql_database.app.name};User ID=sqladmin;Password=${random_password.sql.result};Encrypt=True;TrustServerCertificate=False;"

  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_role_assignment.kv_admin]
}
