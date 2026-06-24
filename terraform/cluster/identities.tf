data "azurerm_dns_zone" "apps" {
  name                = var.dns_zone_name
  resource_group_name = var.dns_resource_group_name
}

resource "azurerm_user_assigned_identity" "cert_manager" {
  name                = "uami-${var.environment}-cert-manager"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_role_assignment" "cert_manager_dns" {
  scope                = data.azurerm_dns_zone.apps.id
  role_definition_name = "DNS Zone Contributor"
  principal_id         = azurerm_user_assigned_identity.cert_manager.principal_id
}

resource "azurerm_federated_identity_credential" "cert_manager" {
  name      = "fic-${var.environment}-cert-manager"
  parent_id = azurerm_user_assigned_identity.cert_manager.id
  audience  = ["api://AzureADTokenExchange"]
  issuer    = data.terraform_remote_state.infra.outputs.aks_oidc_issuer_url
  subject   = "system:serviceaccount:cert-manager:cert-manager"
}

resource "azurerm_user_assigned_identity" "external_dns" {
  name                = "uami-${var.environment}-external-dns"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_role_assignment" "external_dns_zone_contributor" {
  scope                = data.azurerm_dns_zone.apps.id
  role_definition_name = "DNS Zone Contributor"
  principal_id         = azurerm_user_assigned_identity.external_dns.principal_id
}

resource "azurerm_federated_identity_credential" "external_dns" {
  name      = "fic-${var.environment}-external-dns"
  parent_id = azurerm_user_assigned_identity.external_dns.id
  audience  = ["api://AzureADTokenExchange"]
  issuer    = data.terraform_remote_state.infra.outputs.aks_oidc_issuer_url
  subject   = "system:serviceaccount:external-dns:external-dns"
}
