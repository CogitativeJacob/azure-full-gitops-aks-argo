variable "subscription_id" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "resource_group_name" {
  type    = string
  default = "rg-platform-dev"
}

variable "action_group_name" {
  type    = string
  default = "platform-alerts"
}

variable "agc_resource_group_name" {
  type        = string
  description = "Resource group containing AGC traffic controller resources."
}
