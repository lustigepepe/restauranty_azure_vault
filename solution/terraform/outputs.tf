output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "aks_cluster_name" {
  value = azurerm_kubernetes_cluster.aks.name
}

output "key_vault_name" {
  value = azurerm_key_vault.kv.name
}

output "key_vault_uri" {
  value = azurerm_key_vault.kv.vault_uri
}

output "kubelet_identity_object_id" {
  description = "AKS kubelet identity — used by CSI Driver access policy"
  value       = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}

output "kubectl_connect" {
  value = "az aks get-credentials --resource-group ${azurerm_resource_group.rg.name} --name ${azurerm_kubernetes_cluster.aks.name}"
}
