# Terraform Layout

Apply layers in order:

1. `infra`
2. `cluster`
3. `apps`
4. `day2`

The `infra` layer intentionally mirrors the private implementation style:

- `infra/main.tf` consumes local `aks`, `psql`, and `iam` modules.
- `infra/aks` is a thin environment wrapper over `terraform/modules/aks-avm`.
- `infra/psql` is a thin environment wrapper over `terraform/modules/psql-avm`.
- `infra/iam` owns Entra users/groups, AKS role assignments, and the PostgreSQL workload identity.
- `terraform/modules/aks-avm` wraps the AKS Azure Verified Module and includes Azure Monitor, Managed Prometheus, Azure Managed Grafana, and the AGC/Gateway API enablement.
- `terraform/modules/psql-avm` wraps the PostgreSQL Flexible Server Azure Verified Module.

This keeps the public repo close to the actual architecture while replacing account-specific values with examples.

Each layer includes `backend.tf.example`; copy it to `backend.tf` and replace the Azure Storage Account details for your remote state.
