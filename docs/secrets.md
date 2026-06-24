# Secret And Identity Guidance

Prefer Azure Workload Identity over static cloud secrets.

Use federated identities for:

- cert-manager service account: `system:serviceaccount:cert-manager:cert-manager`
- external-dns service account: `system:serviceaccount:external-dns:external-dns`
- PostgreSQL tester service account: `system:serviceaccount:default:psql-sa`

Do not commit:

- Terraform backend access keys.
- Private Git tokens.
- kubeconfigs.
- Azure tenant-specific object IDs unless they are intentionally examples.
- PostgreSQL administrator identities or credentials.

For Argo CD repo access, replace the placeholder secret manifest with External Secrets, SOPS, Sealed Secrets, a GitHub App, or a deploy key workflow.
