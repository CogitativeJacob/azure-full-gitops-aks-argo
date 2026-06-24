data "azurerm_resources" "agc" {
  resource_group_name = var.agc_resource_group_name
  type                = "Microsoft.ServiceNetworking/trafficControllers"
}

data "azurerm_monitor_action_group" "platform" {
  name                = var.action_group_name
  resource_group_name = var.resource_group_name
}

resource "azurerm_monitor_metric_alert" "agc_5xx" {
  name                = "agc-backend-5xx"
  resource_group_name = var.resource_group_name
  scopes              = [data.azurerm_resources.agc.resources[0].id]
  description         = "Fires when Application Gateway for Containers reports backend 5xx responses."
  severity            = 2
  window_size         = "PT5M"
  frequency           = "PT1M"

  criteria {
    metric_namespace = "Microsoft.ServiceNetworking/trafficControllers"
    metric_name      = "BackendHTTPResponseStatus"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 4

    dimension {
      name     = "HttpResponseCode"
      operator = "Include"
      values   = ["5xx"]
    }
  }

  action {
    action_group_id = data.azurerm_monitor_action_group.platform.id
  }
}
