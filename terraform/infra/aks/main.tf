module "aks-avm" {
  source = "../../modules/aks-avm"

  cluster_name           = var.cluster_name
  resource_group_name    = var.resource_group_name
  location               = var.location
  dns_prefix             = var.dns_prefix
  node_count             = var.node_count
  vm_size                = var.vm_size
  admin_group_object_ids = var.admin_group_object_ids
  environment            = var.environment
  tags                   = var.tags
}
