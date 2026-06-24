terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

module "psql-avm" {
  source  = "Azure/avm-res-dbforpostgresql-flexibleserver/azurerm"
  version = "0.2.0"

  location            = var.location
  name                = var.server_name
  resource_group_name = var.resource_group_name

  authentication = {
    active_directory_auth_enabled = true
    password_auth_enabled         = false
  }

  databases = {
    pgdb = {
      charset   = var.database_charset
      collation = var.database_collation
      name      = var.database_name
    }
  }

  enable_telemetry             = var.enable_telemetry
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled
  high_availability            = var.high_availability_mode
  server_version               = var.postgresql_version
  sku_name                     = var.sku_name
  tags                         = var.tags

  ad_administrator = {
    main = {
      tenant_id      = var.identity_tenant_id
      object_id      = var.identity_object_id
      principal_name = var.identity_principal_name
      principal_type = var.identity_principal_type
    }
  }

  public_network_access_enabled = true

  firewall_rules = {
    allow_operator_ip = {
      name             = "allow-operator-ip"
      start_ip_address = var.public_ip_address
      end_ip_address   = var.public_ip_address
    }
  }

  private_endpoints = var.private_endpoints
}
