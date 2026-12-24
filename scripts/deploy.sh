#!/usr/bin/env bash
set -euo pipefail

ENV="${1:-dev}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/infrastructure/environments/${ENV}"

if [[ ! -d "${TF_DIR}" ]]; then
  echo "Error: Environment directory '${TF_DIR}' not found." >&2
  exit 1
fi

echo "==> Initializing Terraform for '${ENV}'..."
if [[ -f "${TF_DIR}/backend.hcl" ]]; then
  terraform -chdir="${TF_DIR}" init -backend-config=backend.hcl
else
  echo "Warning: backend.hcl not found, initializing with local/default backend..."
  terraform -chdir="${TF_DIR}" init -backend=false
fi

echo "==> Planning Terraform changes for '${ENV}'..."
terraform -chdir="${TF_DIR}" plan -out=tfplan

echo "==> Applying Terraform plan for '${ENV}'..."
terraform -chdir="${TF_DIR}" apply -auto-approve tfplan
rm -f "${TF_DIR}/tfplan"

echo "==> Deployment complete for '${ENV}'."
