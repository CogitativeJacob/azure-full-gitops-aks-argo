output "cert_manager_client_id" {
  value = azurerm_user_assigned_identity.cert_manager.client_id
}

output "external_dns_client_id" {
  value = azurerm_user_assigned_identity.external_dns.client_id
}

output "argocd_namespace" {
  value = kubernetes_namespace_v1.argocd.metadata[0].name
}
