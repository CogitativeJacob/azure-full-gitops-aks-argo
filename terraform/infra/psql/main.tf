module "psql-avm" {
  source = "../../modules/psql-avm"

  location                     = var.location
  server_name                  = var.server_name
  resource_group_name          = var.resource_group_name
  database_charset             = var.database_charset
  database_collation           = var.database_collation
  database_name                = var.database_name
  enable_telemetry             = var.enable_telemetry
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled
  high_availability_mode       = var.high_availability_mode
  postgresql_version           = var.postgresql_version
  sku_name                     = var.sku_name
  tags                         = var.tags
  identity_tenant_id           = var.identity_tenant_id
  identity_object_id           = var.identity_object_id
  identity_principal_name      = var.identity_principal_name
  identity_principal_type      = var.identity_principal_type
  public_ip_address            = var.public_ip_address
  private_endpoints            = var.private_endpoints
}
