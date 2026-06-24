variable "subscription_id" {
  type        = string
  description = "Azure subscription ID."
}

variable "tenant_id" {
  type        = string
  description = "Microsoft Entra tenant ID."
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

variable "admin_group_object_ids" {
  type        = list(string)
  description = "Entra group object IDs granted AKS admin access."
  default     = ["11111111-1111-1111-1111-111111111111"]
}

variable "node_count" {
  type    = number
  default = 1
}

variable "node_vm_size" {
  type    = string
  default = "Standard_B4ms"
}

variable "aad_domain" {
  type        = string
  description = "Example Entra domain used by the IAM user module."
  default     = "example.invalid"
}

variable "bootstrap_user_password" {
  type        = string
  sensitive   = true
  description = "Example password for optional demo Entra users."
}

variable "postgres_admin_principal_name" {
  type        = string
  description = "PostgreSQL Entra admin principal name."
  default     = "platform.admin@example.com"
}

variable "postgres_admin_principal_type" {
  type        = string
  description = "PostgreSQL Entra admin principal type."
  default     = "User"
}

variable "postgres_database_name" {
  type    = string
  default = "appdb"
}

variable "public_ip_address" {
  type        = string
  description = "Public IP allowed by the PostgreSQL AVM wrapper firewall rule."
  default     = "198.51.100.10"
}

variable "private_endpoint_subnet_cidr" {
  type    = string
  default = "10.240.0.0/24"
}

variable "agc_subnet_name" {
  type        = string
  description = "Application Gateway for Containers subnet created by the AKS add-on."
  default     = "aks-appgateway"
}

variable "tags" {
  type = map(string)
  default = {
    project = "azure-full-gitops-aks-argo"
  }
}
