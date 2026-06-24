#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if command -v terraform >/dev/null 2>&1; then
  terraform fmt -check -recursive "${repo_root}/terraform"
else
  echo "terraform not found; skipping Terraform fmt check"
fi

if command -v helm >/dev/null 2>&1; then
  helm lint "${repo_root}/kubernetes/helm/azure"
  helm lint "${repo_root}/kubernetes/helm/azure-platform-bootstrap"
  helm lint "${repo_root}/kubernetes/helm/psql-tester"
  helm template azure "${repo_root}/kubernetes/helm/azure" >/tmp/azure-full-gitops-root.rendered.yaml
  helm template azure-platform-bootstrap "${repo_root}/kubernetes/helm/azure-platform-bootstrap" >/tmp/azure-platform-bootstrap.rendered.yaml
  helm template psql-tester "${repo_root}/kubernetes/helm/psql-tester" >/tmp/azure-psql-tester.rendered.yaml
else
  echo "helm not found; skipping Helm lint/render"
fi

echo "Static verification complete"
