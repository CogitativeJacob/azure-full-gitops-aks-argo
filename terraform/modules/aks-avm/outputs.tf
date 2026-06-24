locals {
  kube_admin_config = try(yamldecode(module.aks.kube_admin_config), null)
}

output "aks" {
  description = "AKS contract outputs for downstream states."
  sensitive   = true

  value = {
    name                     = module.aks.name
    resource_id              = module.aks.resource_id
    resource_group_id        = azurerm_resource_group.aks.id
    node_resource_group_name = module.aks.node_resource_group_name

    current_kubernetes_version = module.aks.current_kubernetes_version
    fqdn                       = module.aks.fqdn
    azure_portal_fqdn          = module.aks.azure_portal_fqdn

    oidc_issuer_profile_issuer_url = module.aks.oidc_issuer_profile_issuer_url

    cluster_ca_certificate = module.aks.cluster_ca_certificate
    kube_admin_config      = module.aks.kube_admin_config
    host                   = try(local.kube_admin_config.clusters[0].cluster.server, null)
    client_certificate     = try(local.kube_admin_config.users[0].user["client-certificate-data"], null)
    client_key             = try(local.kube_admin_config.users[0].user["client-key-data"], null)

    identity_principal_id                    = module.aks.identity_principal_id
    identity_tenant_id                       = module.aks.identity_tenant_id
    kubelet_identity                         = module.aks.kubelet_identity
    key_vault_secrets_provider_identity      = module.aks.key_vault_secrets_provider_identity
    ingress_profile_web_app_routing_identity = module.aks.ingress_profile_web_app_routing_identity
    agentpool_resource_ids                   = module.aks.agentpool_resource_ids
  }
}

output "grafana" {
  value = {
    name     = azurerm_dashboard_grafana.platform.name
    id       = azurerm_dashboard_grafana.platform.id
    endpoint = azurerm_dashboard_grafana.platform.endpoint
  }
}

output "monitor_workspace_id" {
  value = azurerm_monitor_workspace.prometheus.id
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.platform.id
}
