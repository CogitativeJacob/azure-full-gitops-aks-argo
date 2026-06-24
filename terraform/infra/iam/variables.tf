variable "aks_resource_group_id" {
  type = string
}

variable "aks_resource_id" {
  type = string
}

variable "psql_server_name" {
  type = string
}

variable "psql_resource_id" {
  type = string
}

variable "aks_oidc_issuer_url" {
  type = string
}

variable "psql_k8s_namespace" {
  type    = string
  default = "default"
}

variable "psql_k8s_sa_name" {
  type    = string
  default = "psql-sa"
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "psql_admin_user" {
  type = string
}

variable "psql_db_name" {
  type = string
}

variable "aad_domain" {
  type = string
}

variable "bootstrap_password" {
  type      = string
  sensitive = true
}

variable "enable_postgres_principal_bootstrap" {
  type    = bool
  default = false
}
