terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.0"
    }
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "aks" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_log_analytics_workspace" "platform" {
  name                = "log-${var.environment}-platform"
  location            = var.location
  resource_group_name = azurerm_resource_group.aks.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_monitor_workspace" "prometheus" {
  name                = "amw-${var.environment}-platform"
  location            = var.location
  resource_group_name = azurerm_resource_group.aks.name
  tags                = var.tags
}

module "aks" {
  source  = "Azure/avm-res-containerservice-managedcluster/azurerm"
  version = "~> 0.4"

  enable_telemetry = false
  enable_rbac      = true

  name       = var.cluster_name
  location   = var.location
  parent_id  = azurerm_resource_group.aks.id
  dns_prefix = var.dns_prefix

  oidc_issuer_profile = {
    enabled = true
  }

  security_profile = {
    workload_identity = {
      enabled = true
    }
  }

  sku = {
    name = "Base"
    tier = "Free"
  }

  default_agent_pool = {
    name            = "systempool"
    count_of        = var.node_count
    vm_size         = var.vm_size
    os_disk_type    = "Managed"
    os_disk_size_gb = 32
  }

  aad_profile = {
    managed                = true
    enable_azure_rbac      = true
    admin_group_object_ids = var.admin_group_object_ids
  }

  network_profile = {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_policy      = "azure"
  }

  role_assignments = {
    current_operator_admin = {
      role_definition_id_or_name = "Azure Kubernetes Service RBAC Cluster Admin"
      principal_id               = data.azurerm_client_config.current.object_id
    }
  }

  diagnostic_settings = {
    aks_diags = {
      workspace_resource_id = azurerm_log_analytics_workspace.platform.id
    }
  }

  addon_profile_oms_agent = {
    enabled = true
    config = {
      log_analytics_workspace_resource_id = azurerm_log_analytics_workspace.platform.id
      use_aad_auth                        = true
    }
  }

  prometheus_workspace_id = azurerm_monitor_workspace.prometheus.id
  azure_monitor_profile = {
    metrics = {
      enabled = true
    }
  }

  tags = var.tags
}

resource "azurerm_dashboard_grafana" "platform" {
  name                              = "graf-${var.environment}-platform"
  resource_group_name               = azurerm_resource_group.aks.name
  location                          = var.location
  api_key_enabled                   = false
  deterministic_outbound_ip_enabled = false
  public_network_access_enabled     = true
  grafana_major_version             = 11
  tags                              = var.tags

  identity {
    type = "SystemAssigned"
  }

  azure_monitor_workspace_integrations {
    resource_id = azurerm_monitor_workspace.prometheus.id
  }
}

resource "azurerm_role_assignment" "grafana_prometheus_reader" {
  scope                = azurerm_monitor_workspace.prometheus.id
  role_definition_name = "Monitoring Data Reader"
  principal_id         = azurerm_dashboard_grafana.platform.identity[0].principal_id
}

resource "azurerm_role_assignment" "grafana_logs_reader" {
  scope                = azurerm_log_analytics_workspace.platform.id
  role_definition_name = "Log Analytics Reader"
  principal_id         = azurerm_dashboard_grafana.platform.identity[0].principal_id
}

resource "azurerm_role_assignment" "grafana_admin" {
  scope                = azurerm_dashboard_grafana.platform.id
  role_definition_name = "Grafana Admin"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azapi_update_resource" "enable_agc_addons" {
  type        = "Microsoft.ContainerService/managedClusters@2025-09-02-preview"
  resource_id = module.aks.resource_id

  body = {
    properties = {
      ingressProfile = {
        applicationLoadBalancer = {
          enabled = true
        }
        gatewayAPI = {
          installation = "Standard"
        }
      }
    }
  }

  depends_on = [module.aks]
}

resource "azurerm_monitor_data_collection_endpoint" "prometheus" {
  name                = "MSProm-${var.location}-cluster"
  resource_group_name = azurerm_resource_group.aks.name
  location            = var.location
  kind                = "Linux"
}

resource "azurerm_monitor_data_collection_rule" "prometheus" {
  name                        = "MSProm-${var.location}-dcr"
  resource_group_name         = azurerm_resource_group.aks.name
  location                    = var.location
  data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.prometheus.id
  kind                        = "Linux"

  destinations {
    monitor_account {
      monitor_account_id = azurerm_monitor_workspace.prometheus.id
      name               = "MonitoringAccount1"
    }
  }

  data_flow {
    streams      = ["Microsoft-PrometheusMetrics"]
    destinations = ["MonitoringAccount1"]
  }

  data_sources {
    prometheus_forwarder {
      name    = "PrometheusDataSource"
      streams = ["Microsoft-PrometheusMetrics"]
    }
  }
}

resource "azurerm_monitor_data_collection_rule_association" "prometheus" {
  name                    = "MSProm-${var.location}-dcra"
  target_resource_id      = module.aks.resource_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.prometheus.id
  description             = "Association of Prometheus data collection rule to AKS cluster."
}
