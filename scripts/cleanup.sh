#!/usr/bin/env bash
set -euo pipefail

ENV="${1:-dev}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/infrastructure/environments/${ENV}"

if [[ ! -d "${TF_DIR}" ]]; then
  echo "Error: Environment directory '${TF_DIR}' not found." >&2
  exit 1
fi

echo "==> Destroying Terraform resources for '${ENV}'..."
terraform -chdir="${TF_DIR}" destroy -auto-approve

echo "==> Cleanup complete for '${ENV}'."
