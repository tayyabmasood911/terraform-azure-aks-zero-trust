output "aks_cluster_id" {
  description = "The Resource ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.id
}

output "aks_cluster_name" {
  description = "The Name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.name
}

output "aks_oidc_issuer_url" {
  description = "The OIDC Issuer URL for Azure AD Workload Identity"
  value       = azurerm_kubernetes_cluster.aks.oidc_issuer_url
}

output "key_vault_id" {
  description = "The Resource ID of Azure Key Vault"
  value       = azurerm_key_vault.vault.id
}

output "key_vault_uri" {
  description = "The URI of the Azure Key Vault"
  value       = azurerm_key_vault.vault.vault_uri
}

output "private_dns_zone_id" {
  description = "Resource ID of the Private DNS zone"
  value       = azurerm_private_dns_zone.aks.id
}
