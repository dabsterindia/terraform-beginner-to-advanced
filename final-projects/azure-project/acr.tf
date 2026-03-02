resource "azurerm_container_registry" "main" {
  name                = "${replace(local.name_prefix, "-", "")}${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = local.is_prod ? "Premium" : "Basic"
  admin_enabled       = false

  dynamic "georeplications" {
    for_each = local.is_prod ? [var.geo_replication_location] : []
    content {
      location                = georeplications.value
      zone_redundancy_enabled = true
    }
  }

  tags = azurerm_resource_group.main.tags
}
