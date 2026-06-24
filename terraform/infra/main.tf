locals {
  environment             = var.environment
  region                  = var.location
  rg_name                 = var.resource_group_name
  identity_principal_name = var.postgres_admin_principal_name
  dns_rg_name             = var.dns_resource_group_name
  dns_zone_name           = var.dns_zone_name

  tags = merge(var.tags, {
    Environment = local.environment
  })
}

module "aks" {
  source = "./aks"

  environment            = local.environment
  location               = local.region
  cluster_name           = "aks-${local.environment}-cluster"
  resource_group_name    = local.rg_name
  dns_prefix             = "aks-${local.environment}"
  node_count             = var.node_count
  vm_size                = var.node_vm_size
  admin_group_object_ids = var.admin_group_object_ids
  tags                   = local.tags
}

data "azurerm_client_config" "current" {}

module "psql" {
  source              = "./psql"
  resource_group_name = local.rg_name
  location            = local.region
  server_name         = "psql-${local.environment}-core"
  tags                = local.tags

  database_name           = var.postgres_database_name
  identity_tenant_id      = data.azurerm_client_config.current.tenant_id
  identity_object_id      = data.azurerm_client_config.current.object_id
  identity_principal_name = local.identity_principal_name
  identity_principal_type = var.postgres_admin_principal_type
  public_ip_address       = var.public_ip_address

  private_endpoints = {
    pe1 = {
      name                          = "pe-psql-${local.environment}-core"
      subnet_resource_id            = azurerm_subnet.pe_subnet.id
      private_dns_zone_resource_ids = [azurerm_private_dns_zone.psql.id]
    }
  }

  depends_on = [azurerm_private_dns_zone_virtual_network_link.psql_vnet_link]
}

module "iam" {
  source = "./iam"

  aks_resource_group_id = module.aks.aks.aks.resource_group_id
  aks_resource_id       = module.aks.aks.aks.resource_id
  psql_server_name      = module.psql.name
  psql_resource_id      = module.psql.resource_id
  aks_oidc_issuer_url   = module.aks.aks.aks.oidc_issuer_profile_issuer_url
  location              = local.region
  resource_group_name   = local.rg_name
  psql_admin_user       = local.identity_principal_name
  psql_db_name          = module.psql.db_name
  aad_domain            = var.aad_domain
  bootstrap_password    = var.bootstrap_user_password
}

resource "azurerm_subnet" "pe_subnet" {
  name                 = "pe-subnet"
  resource_group_name  = module.aks.aks.aks.node_resource_group_name
  virtual_network_name = data.azurerm_resources.aks_vnet.resources[0].name
  address_prefixes     = [var.private_endpoint_subnet_cidr]
}

resource "azurerm_private_dns_zone" "psql" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = local.rg_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "psql_vnet_link" {
  name                  = "psql-vnet-link"
  resource_group_name   = local.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.psql.name
  virtual_network_id    = data.azurerm_resources.aks_vnet.resources[0].id
}

data "azurerm_resources" "aks_vnet" {
  resource_group_name = module.aks.aks.aks.node_resource_group_name
  type                = "Microsoft.Network/virtualNetworks"

  depends_on = [module.aks]
}

data "azurerm_subnet" "agc_subnet" {
  name                 = var.agc_subnet_name
  virtual_network_name = data.azurerm_resources.aks_vnet.resources[0].name
  resource_group_name  = module.aks.aks.aks.node_resource_group_name
}
