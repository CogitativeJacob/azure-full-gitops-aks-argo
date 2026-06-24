output "aks" {
  description = "All AKS outputs, preserving the private repo wrapper shape."
  value       = module.aks-avm
  sensitive   = true
}

output "grafana" {
  value = module.aks-avm.grafana
}

output "monitor_workspace_id" {
  value = module.aks-avm.monitor_workspace_id
}

output "log_analytics_workspace_id" {
  value = module.aks-avm.log_analytics_workspace_id
}
