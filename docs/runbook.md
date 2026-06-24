# Runbook

## Prerequisites

- Azure subscription and tenant access.
- Azure CLI authenticated with permissions to create AKS, identities, DNS role assignments, PostgreSQL, monitoring, and role assignments.
- Azure DNS zone for application hostnames.
- Terraform remote state storage, usually an Azure Storage Account container per layer.
- `kubelogin` available for local AKS auth if you use exec-based provider auth.
- A Git repository reachable by Argo CD.

## 1. Infra

```bash
cd terraform/infra
cp terraform.tfvars.example terraform.tfvars
cp backend.tf.example backend.tf
terraform init
terraform apply
```

Confirm outputs include AKS OIDC issuer URL, kube connection material, AGC subnet ID, PostgreSQL FQDN, PostgreSQL DB metadata, and workload identity client IDs.

## 2. Cluster

```bash
cd ../cluster
cp terraform.tfvars.example terraform.tfvars
cp backend.tf.example backend.tf
terraform init
terraform apply
```

This layer installs Argo CD and creates managed identities/federated credentials for cert-manager and external-dns.

## 3. Apps

```bash
cd ../apps
cp terraform.tfvars.example terraform.tfvars
cp backend.tf.example backend.tf
terraform init
terraform apply
```

This creates the root Argo CD Application. Argo CD then fans out into cert-manager, platform bootstrap, podinfo, and the PostgreSQL tester.

## 4. Day 2

```bash
cd ../day2
cp terraform.tfvars.example terraform.tfvars
cp backend.tf.example backend.tf
terraform init
terraform plan
```

Review alert dimensions before applying. The AGC alert is intentionally an example and should be tested with controlled 5xx traffic.

## Known Sharp Edges

- Gateway, wildcard Certificate, and HTTPRoute ordering needs care. This scaffold creates an explicit wildcard `Certificate` before app routes.
- Repo credentials are shown as a placeholder secret flow. Use a short-lived credential, External Secrets, SOPS, or another managed approach for real deployments.
- PostgreSQL principal creation is represented as a Terraform example, but production usage should avoid brittle local-exec assumptions.
