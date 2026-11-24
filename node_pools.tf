# ==============================================================================
# Isolated User Workload Node Pool
# ==============================================================================

resource "azurerm_kubernetes_cluster_node_pool" "user" {
  name                  = "workload"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks.id
  vm_size               = "Standard_D4s_v5"
  vnet_subnet_id        = azurerm_subnet.aks.id
  zones                 = ["1", "2", "3"]
  
  # Elastic Autoscaling
  enable_auto_scaling = true
  min_count           = var.user_node_min_count
  max_count           = var.user_node_max_count

  # Security & Ephemeral Disk
  os_disk_type    = "Ephemeral"
  os_disk_size_gb = 128
  os_sku          = "Ubuntu"

  upgrade_settings {
    max_surge = "33%"
  }

  node_labels = {
    "nodepool"    = "workload"
    "environment" = "production"
    "workload"    = "general"
  }

  tags = var.tags
}
