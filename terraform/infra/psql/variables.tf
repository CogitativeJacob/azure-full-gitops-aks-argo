variable "location" {
  type = string
}

variable "server_name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "database_charset" {
  type    = string
  default = "UTF8"
}

variable "database_collation" {
  type    = string
  default = "en_US.utf8"
}

variable "database_name" {
  type    = string
  default = "appdb"
}

variable "enable_telemetry" {
  type    = bool
  default = false
}

variable "geo_redundant_backup_enabled" {
  type    = bool
  default = false
}

variable "high_availability_mode" {
  type    = string
  default = "SameZone"
}

variable "postgresql_version" {
  type    = string
  default = "16"
}

variable "sku_name" {
  type    = string
  default = "B_Standard_B1ms"
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "identity_tenant_id" {
  type = string
}

variable "identity_object_id" {
  type = string
}

variable "identity_principal_name" {
  type = string
}

variable "identity_principal_type" {
  type = string
}

variable "public_ip_address" {
  type = string
}

variable "private_endpoints" {
  type = map(object({
    name                          = optional(string, null)
    subnet_resource_id            = string
    private_dns_zone_resource_ids = optional(set(string), [])
  }))
  default = {}
}
