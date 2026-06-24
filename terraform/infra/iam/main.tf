locals {
  aks_access_policies = {
    rg_reader = {
      principal_type = "user"
      principal_key  = "test-user"
      role           = "Reader"
      scope          = var.aks_resource_group_id
    }
    aks_pull_creds = {
      principal_type = "user"
      principal_key  = "test-user"
      role           = "Azure Kubernetes Service Cluster User Role"
      scope          = var.aks_resource_id
    }
    aks_writers = {
      principal_type = "group"
      principal_key  = "aks_writers"
      role           = "Azure Kubernetes Service RBAC Writer"
      scope          = var.aks_resource_id
    }
  }
}

resource "azurerm_role_assignment" "aks_roles" {
  for_each = local.aks_access_policies

  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id = (
    each.value.principal_type == "group"
    ? azuread_group.groups[each.value.principal_key].object_id
    : azuread_user.users[each.value.principal_key].object_id
  )
}
