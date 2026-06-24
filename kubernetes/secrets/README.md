# Secret Placeholders

Do not commit real secrets here. For a real deployment, replace these examples with one of:

- External Secrets Operator with Azure Key Vault.
- SOPS-encrypted manifests.
- Sealed Secrets.
- A GitHub App or deploy key flow for Argo CD repository access.

Terraform includes `argocd_repo_password` only to show the bootstrap dependency. It should not be the long-term production pattern.
