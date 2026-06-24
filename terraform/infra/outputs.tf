output "aks_name" {
  value = module.aks.aks.aks.name
}

output "aks_resource_id" {
  value = module.aks.aks.aks.resource_id
}

output "aks_node_resource_group_name" {
  value = module.aks.aks.aks.node_resource_group_name
}

output "aks_oidc_issuer_url" {
  value = module.aks.aks.aks.oidc_issuer_profile_issuer_url
}

output "aks_host" {
  value     = module.aks.aks.aks.host
  sensitive = true
}

output "aks_cluster_ca_certificate" {
  value     = module.aks.aks.aks.cluster_ca_certificate
  sensitive = true
}

output "aks_client_certificate" {
  value     = module.aks.aks.aks.client_certificate
  sensitive = true
}

output "aks_client_key" {
  value     = module.aks.aks.aks.client_key
  sensitive = true
}

output "alb_subnet_id" {
  value = data.azurerm_subnet.agc_subnet.id
}

output "psql_fqdn" {
  value = azurerm_postgresql_flexible_server.app.fqdn
}

output "psql_db_name" {
  value = azurerm_postgresql_flexible_server_database.app.name
}

output "psql_db_username" {
  value = module.iam.psql_db_username
}

output "psql_workload_client_id" {
  value = module.iam.psql_uami_client_id
}

output "monitor_workspace_id" {
  value = module.aks.monitor_workspace_id
}

output "log_analytics_workspace_id" {
  value = module.aks.log_analytics_workspace_id
}

output "grafana" {
  value = module.aks.grafana
}
