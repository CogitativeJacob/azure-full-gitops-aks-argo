data "terraform_remote_state" "infra" {
  backend = "azurerm"

  config = {
    resource_group_name  = var.infra_state.resource_group_name
    storage_account_name = var.infra_state.storage_account_name
    container_name       = var.infra_state.container_name
    key                  = var.infra_state.key
    use_azuread_auth     = true
  }
}
