# ==============================================================================
# Private AKS Cluster with Zero-Trust Controls
# ==============================================================================

resource "azurerm_kubernetes_cluster" "aks" {
  name                       = var.cluster_name
  location                   = azurerm_resource_group.aks.location
  resource_group_name        = azurerm_resource_group.aks.name
  dns_prefix_private_cluster = "aks-zero-trust"
  kubernetes_version         = var.kubernetes_version

  # 1. Private Cluster Security
  private_cluster_enabled = true
  private_dns_zone_id     = azurerm_private_dns_zone.aks.id

  # 2. Managed Identity
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks_control_plane.id]
  }

  # 3. Workload Identity & OIDC Issuer
  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  # 4. Zero-Trust Azure Policy (Gatekeeper OPA)
  azure_policy_enabled = true

  # 5. Azure Key Vault Secrets Provider
  key_vault_secrets_provider {
    secret_rotation_enabled  = true
    secret_rotation_interval = "2m"
  }

  # 6. System Node Pool (Tainted for critical addons only)
  default_node_pool {
    name                         = "system"
    node_count                   = var.system_node_count
    vm_size                      = "Standard_D2s_v5"
    vnet_subnet_id               = azurerm_subnet.aks.id
    zones                        = ["1", "2", "3"]
    only_critical_addons_enabled = true
    os_disk_type                 = "Ephemeral"
    os_disk_size_gb              = 64

    upgrade_settings {
      max_surge = "33%"
    }

    node_labels = {
      "nodepool" = "system"
      "tier"     = "control"
    }

    tags = var.tags
  }

  # 7. Azure CNI Overlay with Azure Network Policies
  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_policy      = "azure"
    load_balancer_sku   = "standard"
    service_cidr        = "172.16.0.0/16"
    dns_service_ip      = "172.16.0.10"
    pod_cidr            = "192.168.0.0/16"
  }

  tags = var.tags

  depends_on = [
    azurerm_role_assignment.aks_dns_contributor,
    azurerm_role_assignment.aks_network_contributor
  ]
}
