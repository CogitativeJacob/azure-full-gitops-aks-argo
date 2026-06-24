variable "repo_url" {
  type    = string
  default = "https://github.com/example/azure-full-gitops-aks-argo.git"
}

variable "repo_revision" {
  type    = string
  default = "main"
}

variable "infra_state" {
  type = object({
    resource_group_name  = string
    storage_account_name = string
    container_name       = string
    key                  = string
  })
}

variable "cluster_state" {
  type = object({
    resource_group_name  = string
    storage_account_name = string
    container_name       = string
    key                  = string
  })
}

variable "subscription_id" {
  type = string
}

variable "dns_zone_name" {
  type    = string
  default = "apps.example.com"
}

variable "dns_resource_group_name" {
  type    = string
  default = "rg-dns-example"
}
