# Decisions

## Split Terraform State By Lifecycle

The project uses separate `infra`, `cluster`, `apps`, and `day2` states because each layer has different provider requirements.

`infra` can run with Azure providers only. `cluster` needs AKS to exist before Kubernetes and Helm providers can connect. `apps` needs Argo CD to exist before it can seed the root Application. `day2` should not be coupled to cluster creation because alerts and operational experiments change at a different pace.

## Use Local Environment Modules Over One Giant Root Module

The public scaffold keeps the same style as the private implementation:

- `infra/main.tf` composes `aks`, `psql`, and `iam`.
- `infra/aks` wraps the reusable AKS AVM module.
- `infra/psql` wraps the reusable PostgreSQL AVM module.
- `infra/iam` owns Entra groups, role assignments, and workload identities.

That gives the root layer a readable story while preserving reusable lower-level modules.

## Bootstrap Argo CD With Terraform, Then Stop

Terraform installs Argo CD because nothing else can reconcile Argo CD before it exists. Terraform also creates the root Application because Argo CD needs one entrypoint into Git.

After that, child Applications belong to Argo CD. This avoids Terraform and Argo fighting over the same Kubernetes objects.

## Prefer Workload Identity Over Static Azure Secrets

cert-manager, external-dns, and the PostgreSQL tester all use Azure Workload Identity. That means the important binding is not a secret value; it is the agreement between:

- Azure user-assigned managed identity.
- Federated identity credential.
- AKS OIDC issuer.
- Kubernetes namespace and service account subject.
- Service account annotation and pod label.

The tradeoff is ordering. Identity, role assignment, federated credential, service account, and controller values all have to match exactly.

## Use AGC Through Gateway API

Application Gateway for Containers is treated as the managed data plane, not as a hand-configured ingress appliance. The platform declares `ApplicationLoadBalancer`, `Gateway`, and `HTTPRoute` resources, and the Azure controller turns those into Azure-side routing behavior.

This keeps the Kubernetes API as the platform contract. It also means the full Azure subnet ID and Gateway readiness details matter. Those are values the platform has to pass through intentionally, not facts the chart should guess.

## Make TLS Explicit

The Gateway references a TLS secret. If that secret does not exist, route readiness can become confusing. The chart therefore includes an explicit wildcard `Certificate` resource rather than relying on manual certificate creation.

Gateway-shim may be a fine future refinement, but the public reference keeps the certificate visible so readers can understand the dependency.

## Keep Managed Observability In Azure

This project uses Azure Monitor, Managed Prometheus, Log Analytics, and Azure Managed Grafana rather than recreating the self-hosted observability stack inside AKS.

The benefit is less in-cluster operational weight. The cost is that Azure role assignments and workspace integrations become part of the platform correctness story.
