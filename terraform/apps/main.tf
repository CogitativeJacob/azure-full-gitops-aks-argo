locals {
  platform_values = {
    repo = {
      url      = var.repo_url
      revision = var.repo_revision
    }
    spec = {
      clusterIssuer = {
        subscriptionID    = var.subscription_id
        resourceGroupName = var.dns_resource_group_name
        hostedZoneName    = var.dns_zone_name
        clientID          = data.terraform_remote_state.cluster.outputs.cert_manager_client_id
      }
      alb = {
        subnetId = data.terraform_remote_state.infra.outputs.alb_subnet_id
      }
      psql = {
        clientId = data.terraform_remote_state.infra.outputs.psql_workload_client_id
        fqdn     = data.terraform_remote_state.infra.outputs.psql_fqdn
        dbName   = data.terraform_remote_state.infra.outputs.psql_db_name
        dbUser   = data.terraform_remote_state.infra.outputs.psql_db_username
      }
    }
  }
}

resource "kubernetes_manifest" "root_application" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"
    metadata = {
      name      = "cluster-bootstrap"
      namespace = "argocd"
      finalizers = [
        "resources-finalizer.argocd.argoproj.io",
      ]
    }
    spec = {
      project = "default"
      destination = {
        namespace = "argocd"
        server    = "https://kubernetes.default.svc"
      }
      source = {
        repoURL        = var.repo_url
        path           = "kubernetes/helm/azure"
        targetRevision = var.repo_revision
        helm = {
          values = yamlencode(local.platform_values)
        }
      }
      syncPolicy = {
        automated = {
          prune    = true
          selfHeal = true
        }
        syncOptions = [
          "CreateNamespace=true",
          "RespectIgnoreDifferences=true",
          "ServerSideApply=true",
        ]
      }
    }
  }
}
