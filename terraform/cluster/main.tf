resource "kubernetes_namespace_v1" "argocd" {
  metadata {
    name = "argocd"
  }
}

resource "helm_release" "argocd" {
  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  namespace  = kubernetes_namespace_v1.argocd.metadata[0].name
  wait       = true
  timeout    = 900

  values = [
    yamlencode({
      configs = {
        params = {
          "server.insecure" = true
        }
      }
    })
  ]
}

resource "kubernetes_secret_v1" "repo_creds" {
  metadata {
    name      = "github-repo-creds"
    namespace = kubernetes_namespace_v1.argocd.metadata[0].name
    labels = {
      "argocd.argoproj.io/secret-type" = "repo-creds"
    }
  }

  type = "Opaque"

  data = {
    url      = var.argocd_repo_url
    username = var.argocd_repo_username
    password = var.argocd_repo_password
  }

  depends_on = [helm_release.argocd]
}

resource "kubernetes_namespace_v1" "external_dns" {
  metadata {
    name = "external-dns"
  }
}

resource "kubernetes_secret_v1" "external_dns_azure" {
  metadata {
    name      = "external-dns-azure"
    namespace = kubernetes_namespace_v1.external_dns.metadata[0].name
  }

  type = "Opaque"

  data = {
    "azure.json" = jsonencode({
      tenantId                     = var.tenant_id
      subscriptionId               = var.subscription_id
      resourceGroup                = var.dns_resource_group_name
      useWorkloadIdentityExtension = true
    })
  }
}

resource "helm_release" "external_dns" {
  name             = "external-dns"
  repository       = "https://kubernetes-sigs.github.io/external-dns/"
  chart            = "external-dns"
  namespace        = kubernetes_namespace_v1.external_dns.metadata[0].name
  create_namespace = false

  values = [
    yamlencode({
      provider   = "azure"
      sources    = ["gateway-httproute"]
      policy     = "upsert-only"
      txtOwnerId = "aks-${var.environment}"
      azure = {
        useWorkloadIdentityExtension = true
      }
      extraVolumes = [{
        name = "azure-config"
        secret = {
          secretName = kubernetes_secret_v1.external_dns_azure.metadata[0].name
        }
      }]
      extraVolumeMounts = [{
        name      = "azure-config"
        mountPath = "/etc/kubernetes"
        readOnly  = true
      }]
      serviceAccount = {
        create = true
        name   = "external-dns"
        annotations = {
          "azure.workload.identity/client-id" = azurerm_user_assigned_identity.external_dns.client_id
        }
      }
      podLabels = {
        "azure.workload.identity/use" = "true"
      }
      extraArgs = [
        "--azure-resource-group=${var.dns_resource_group_name}",
        "--azure-subscription-id=${var.subscription_id}",
        "--domain-filter=${var.dns_zone_name}",
        "--azure-user-assigned-identity-client-id=${azurerm_user_assigned_identity.external_dns.client_id}",
      ]
    })
  ]
}
