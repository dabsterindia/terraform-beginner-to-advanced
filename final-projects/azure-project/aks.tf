# ─── Managed Identity for AKS ────────────────────────────────────────────────

resource "azurerm_user_assigned_identity" "aks" {
  name                = "${local.name_prefix}-aks-identity"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tags                = azurerm_resource_group.main.tags
}

# ─── AKS Cluster ──────────────────────────────────────────────────────────────

resource "azurerm_kubernetes_cluster" "main" {
  name                = "${local.name_prefix}-aks"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  dns_prefix          = "${local.name_prefix}-aks"
  kubernetes_version  = var.kubernetes_version

  # System node pool
  default_node_pool {
    name                 = "system"
    node_count           = 2
    vm_size              = var.system_node_vm_size
    os_disk_size_gb      = 50
    os_disk_type         = "Managed"
    vnet_subnet_id       = azurerm_subnet.aks.id
    type                 = "VirtualMachineScaleSets"
    enable_auto_scaling  = true
    min_count            = 1
    max_count            = 3
    only_critical_addons_enabled = true  # System pool: system workloads only

    tags = {
      nodepool = "system"
    }
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks.id]
  }

  # Network
  network_profile {
    network_plugin     = "azure"
    network_policy     = "azure"
    service_cidr       = "10.100.0.0/16"
    dns_service_ip     = "10.100.0.10"
    load_balancer_sku  = "standard"
  }

  # Addons
  azure_policy_enabled = true

  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  }

  # RBAC
  azure_active_directory_role_based_access_control {
    managed                = true
    azure_rbac_enabled     = true
  }

  # Auto-upgrade
  automatic_channel_upgrade = local.is_prod ? "stable" : "patch"

  maintenance_window {
    allowed {
      day   = "Sunday"
      hours = [0, 2]
    }
  }

  tags = azurerm_resource_group.main.tags

  lifecycle {
    ignore_changes = [
      default_node_pool[0].node_count,
      kubernetes_version,
    ]
  }
}

# ─── User Node Pool ───────────────────────────────────────────────────────────

resource "azurerm_kubernetes_cluster_node_pool" "user" {
  name                  = "user"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  vm_size               = var.user_node_vm_size
  vnet_subnet_id        = azurerm_subnet.aks.id
  enable_auto_scaling   = true
  min_count             = var.user_min_count
  max_count             = var.user_max_count
  node_count            = var.user_min_count
  os_disk_size_gb       = 50
  mode                  = "User"

  node_labels = {
    role = "user"
  }

  tags = azurerm_resource_group.main.tags
}

# ─── ACR Integration ──────────────────────────────────────────────────────────

resource "azurerm_role_assignment" "aks_acr_pull" {
  principal_id                     = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.main.id
  skip_service_principal_aad_check = true
}
