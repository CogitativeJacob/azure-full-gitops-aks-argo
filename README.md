# Azure Full GitOps with AKS and Argo

This is a public-safe reference implementation for an Azure-native GitOps platform built around AKS, Argo CD, Terraform, Gateway API, Azure Application Gateway for Containers, Azure DNS, Azure Workload Identity, PostgreSQL Flexible Server, and Azure-managed observability.

The original implementation lives in a private repo. This folder keeps the architecture and implementation shape while replacing tenant IDs, subscription IDs, DNS zones, resource group names, repository URLs, tokens, database identities, and account-specific values with examples.

## Layout

```text
terraform/infra/        AKS, monitoring, PostgreSQL, identities, DNS permissions, AGC subnet output.
terraform/cluster/      Argo CD, cert-manager/external-dns identities, controller bootstrap.
terraform/apps/         Root Argo CD Application that hands platform state to GitOps.
terraform/day2/         Operational experiments such as AGC metric alerts.
kubernetes/helm/azure/  Argo CD app-of-apps chart.
kubernetes/helm/azure-platform-bootstrap/
                        Gateway API, ALB, ClusterIssuer, wildcard Certificate, Argo route.
kubernetes/helm/psql-tester/
                        Sample workload using Azure Workload Identity for PostgreSQL.
docs/                   Architecture, runbook, secret guidance, and project hub summaries.
scripts/verify.sh       Static checks for Terraform formatting and Helm rendering.
```

## Provisioning Flow

1. Apply `terraform/infra` to create AKS and Azure resources.
2. Apply `terraform/cluster` after AKS exists so Kubernetes and Helm providers can connect.
3. Apply `terraform/apps` after Argo CD exists to create the root app-of-apps Application.
4. Let Argo CD reconcile `kubernetes/helm/azure`.
5. Apply `terraform/day2` for alerts and operational experiments after the platform resources exist.

That split is intentional. AKS must exist before the Kubernetes and Helm providers can plan cleanly, and Argo CD should own steady-state Kubernetes applications after the initial seed.

For the deeper system design, including the AGC/Gateway API request path and the main tradeoffs, see [docs/architecture.md](docs/architecture.md) and [docs/decisions.md](docs/decisions.md).

## Quick Start

```bash
az login
az account set --subscription "<subscription-id>"
```

For each Terraform layer:

```bash
cd terraform/infra
cp terraform.tfvars.example terraform.tfvars
cp backend.tf.example backend.tf
terraform init
terraform plan
```

Apply layers in this order:

```text
terraform/infra
terraform/cluster
terraform/apps
terraform/day2
```

## Replace Before Running

Search for and replace:

- `00000000-0000-0000-0000-000000000000`
- `11111111-1111-1111-1111-111111111111`
- `example.com`
- `apps.example.com`
- `rg-platform-dev`
- `sttfstateexample`
- `https://github.com/example/azure-full-gitops-aks-argo.git`
- `<replace-me>`

Do not commit real Terraform state config, kubeconfigs, Azure credentials, private repo tokens, database admin identities, DNS zone details, or tenant-specific object IDs.
