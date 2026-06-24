# Architecture

This project translates the self-hosted GitOps pattern into Azure while keeping the same core rule: cloud resources are created by Terraform, and long-running Kubernetes application state is reconciled by Argo CD.

The point is not only to make an AKS cluster. The point is to show a full platform path: AKS exists, Argo CD pulls desired state from Git, Gateway API exposes applications through Azure Application Gateway for Containers, Azure DNS and cert-manager handle names and TLS, and workloads authenticate to Azure services through Workload Identity instead of static secrets.

## Ownership Boundaries

- Terraform `infra` owns Azure resources through the same local module style as the private repo: `infra/aks` wraps the AKS AVM wrapper, `infra/psql` wraps the PostgreSQL AVM wrapper, and `infra/iam` owns Entra groups, AKS role assignments, and workload managed identities.
- Terraform `cluster` owns the first in-cluster bootstrap: Argo CD, cert-manager identity, external-dns identity, and controller Helm releases that need cluster connectivity.
- Terraform `apps` owns one root Argo CD `Application`.
- Argo CD owns the app-of-apps layer and continuing Kubernetes application state.
- Terraform `day2` owns Azure-side operational experiments such as metric alerts.

This split exists because the providers have real lifecycle constraints. Azure resources can be planned before AKS exists. Kubernetes and Helm resources cannot. The state boundary keeps Terraform from trying to configure a cluster before Azure has created one.

## Layer By Layer

`terraform/infra` creates the platform foundation. Its root module consumes the same local modules as the private implementation:

- `infra/aks` wraps `terraform/modules/aks-avm`.
- `infra/psql` wraps `terraform/modules/psql-avm`.
- `infra/iam` owns Entra users/groups, AKS role assignments, and the PostgreSQL workload identity.

The AKS wrapper enables the features the later platform depends on: Entra/RBAC, OIDC issuer, Azure Workload Identity, Azure CNI overlay, Managed Prometheus, Log Analytics, Azure Managed Grafana, and AGC/Gateway API support. It also exports a contract consumed by later Terraform layers: API server connection material, OIDC issuer URL, node resource group, AGC subnet ID, monitoring IDs, and Grafana information.

`terraform/cluster` is the first layer that uses Kubernetes and Helm providers. It installs Argo CD and creates the Azure identities for cert-manager and external-dns. Those identities get DNS Zone Contributor at the Azure DNS zone scope and federated credentials tied to exact Kubernetes service account subjects.

`terraform/apps` creates one root Argo CD Application. It reads remote state from `infra` and `cluster`, then passes values such as DNS zone name, ALB subnet ID, cert-manager identity client ID, PostgreSQL FQDN, and workload identity client ID into the GitOps chart.

`terraform/day2` is deliberately separate. It is where Azure-side operational resources, such as AGC metric alerts, can evolve without coupling app bootstrap to alerting experiments.

## GitOps Handoff

Terraform installs Argo CD because Argo cannot manage itself before it exists. Terraform then creates one root Application that points at `kubernetes/helm/azure`. After that, child Applications and platform resources converge through Git.

The Argo chart is an app-of-apps entrypoint:

- `cert-manager` is installed early because certificates and DNS-01 challenges are prerequisites for the Gateway path.
- `azure-platform-bootstrap` creates the AGC-facing platform resources: `ApplicationLoadBalancer`, `ClusterIssuer`, wildcard `Certificate`, shared `Gateway`, and the Argo CD `HTTPRoute`.
- `podinfo` is a small ingress smoke test.
- `psql-tester` validates the full workload path: GitOps deployment, Gateway routing, Workload Identity, and PostgreSQL access.

Sync waves are used to encode the dependency order. They are not a replacement for readiness checks, but they make the intended sequence clear and reduce avoidable races.

## How AGC Works Here

Application Gateway for Containers is the Azure-managed data plane. Gateway API is the Kubernetes-facing control surface. Instead of configuring a classic Application Gateway directly, the platform declares Kubernetes resources and lets the Azure ALB controller reconcile Azure networking behind them.

The flow is:

```text
public DNS record
  -> Application Gateway for Containers
  -> Gateway listener
  -> HTTPRoute
  -> Kubernetes Service
  -> Pod
```

The key Kubernetes resources are:

- `ApplicationLoadBalancer`: associates the Kubernetes ALB object with the Azure subnet used by AGC.
- `Gateway`: defines the listener, protocol, TLS behavior, and route attachment policy.
- `HTTPRoute`: maps hostnames and paths to Kubernetes Services.
- `Certificate`: creates the TLS secret referenced by the Gateway listener.

The subnet ID matters. The `ApplicationLoadBalancer` needs the full Azure subnet resource ID, not just a subnet name. That is why `terraform/infra` discovers and outputs the AGC subnet ID, and `terraform/apps` passes it into Argo CD.

TLS ordering also matters. A Gateway listener that references a missing certificate secret can block useful route readiness. This scaffold creates an explicit wildcard `Certificate` before the `Gateway` and routes, which captures the lesson from the original project: certificate creation should be part of GitOps state, not a manual rescue step.

## DNS And TLS

cert-manager uses Azure DNS DNS-01 challenges. It does not store an Azure client secret. Instead:

1. Terraform creates a user-assigned managed identity.
2. Terraform grants that identity `DNS Zone Contributor` on the Azure DNS zone.
3. Terraform creates a federated identity credential for `system:serviceaccount:cert-manager:cert-manager`.
4. The cert-manager service account is annotated with the identity client ID.
5. cert-manager uses the projected service account token to authenticate to Azure and complete DNS-01 challenges.

external-dns follows the same pattern with a separate identity and service account. Keeping the identities separate reduces blast radius and makes it easier to reason about what each controller can change.

## Workload Identity And PostgreSQL

The PostgreSQL tester exists because a platform needs at least one workload that exercises the complete path. It proves that an application can be deployed by Argo CD, exposed through Gateway API, and authenticate to Azure Database for PostgreSQL without static database passwords.

The identity path is intentionally strict:

- `terraform/infra/iam` creates a user-assigned managed identity for the workload.
- A federated identity credential maps the AKS OIDC issuer to `system:serviceaccount:default:psql-sa`.
- The Helm chart creates `psql-sa` with the `azure.workload.identity/client-id` annotation.
- The pod is labeled with `azure.workload.identity/use: "true"`.
- The app requests an Azure token for PostgreSQL and uses that token as the database password.

The example keeps the database principal bootstrap visible because it was part of the original implementation, but it is treated as a lab pattern. A production-quality version should review that local execution path and likely move database principal creation into a more controlled migration process.

## Azure-Native Platform Pieces

- AKS with Entra/RBAC, OIDC issuer, Workload Identity, Azure CNI overlay, Managed Prometheus, and Azure Monitor integration.
- Azure DNS with cert-manager and external-dns using separate user-assigned managed identities.
- Application Gateway for Containers with Gateway API resources.
- PostgreSQL Flexible Server with a workload identity based validation app.
- Azure Managed Grafana and Log Analytics for managed observability.

## Observability

The self-hosted version of this platform used Prometheus, Loki, Tempo, Grafana, and Alloy. The Azure version intentionally leans on managed Azure services:

- Log Analytics stores AKS/container logs and diagnostics.
- Azure Monitor Workspace backs Managed Prometheus metrics.
- Azure Managed Grafana reads from Azure Monitor and Log Analytics.
- The day-2 layer starts the alerting story with an AGC backend 5xx metric alert.

This is a design tradeoff. Managed observability reduces in-cluster maintenance, but it moves correctness into Azure resource wiring and role assignments. Grafana can exist and still be useless if its managed identity cannot read the monitor workspace or Log Analytics workspace.

## Request Path Example

For the PostgreSQL tester, the intended runtime path is:

```text
psql-tester.apps.example.com
  -> Azure DNS record managed by external-dns
  -> Application Gateway for Containers
  -> apps-gw Gateway HTTPS listener
  -> psql-tester HTTPRoute
  -> psql-tester Service
  -> psql-tester Pod
  -> Azure Workload Identity token
  -> Azure Database for PostgreSQL
```

That one path touches most of the platform: DNS, TLS, Gateway API, AGC, Argo CD, Helm, Workload Identity, and PostgreSQL.
