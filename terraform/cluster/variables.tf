variable "subscription_id" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "location" {
  type    = string
  default = "eastus2"
}

variable "resource_group_name" {
  type    = string
  default = "rg-platform-dev"
}

variable "dns_zone_name" {
  type    = string
  default = "apps.example.com"
}

variable "dns_resource_group_name" {
  type    = string
  default = "rg-dns-example"
}

variable "infra_state" {
  type = object({
    resource_group_name  = string
    storage_account_name = string
    container_name       = string
    key                  = string
  })
}

variable "argocd_repo_url" {
  type    = string
  default = "https://github.com/example/azure-full-gitops-aks-argo.git"
}

variable "argocd_repo_username" {
  type    = string
  default = "git"
}

variable "argocd_repo_password" {
  type        = string
  sensitive   = true
  description = "Prefer External Secrets or a short-lived token. This exists for bootstrap parity."
}
