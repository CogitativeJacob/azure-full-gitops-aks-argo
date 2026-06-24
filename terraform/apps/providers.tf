provider "kubernetes" {
  host                   = data.terraform_remote_state.infra.outputs.aks_host
  cluster_ca_certificate = base64decode(data.terraform_remote_state.infra.outputs.aks_cluster_ca_certificate)
  client_certificate     = base64decode(data.terraform_remote_state.infra.outputs.aks_client_certificate)
  client_key             = base64decode(data.terraform_remote_state.infra.outputs.aks_client_key)
}
