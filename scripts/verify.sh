#!/usr/bin/env bash
set -euo pipefail

ENV="${1:-dev}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/infrastructure/environments/${ENV}"

echo "==> Checking Terraform formatting..."
terraform fmt -check -recursive "${ROOT_DIR}"

echo "==> Validating Terraform configuration for '${ENV}'..."
terraform -chdir="${TF_DIR}" validate

if command -v curl >/dev/null 2>&1; then
  PUBLIC_IP="$(terraform -chdir="${TF_DIR}" output -raw instance_public_ip 2>/dev/null || true)"
  if [[ -n "${PUBLIC_IP}" ]]; then
    echo "==> Checking HTTP endpoint at http://${PUBLIC_IP}/ ..."
    curl -fsS --max-time 5 "http://${PUBLIC_IP}/" >/dev/null && echo "HTTP endpoint OK"
  else
    echo "Info: instance_public_ip output not available yet; skipping HTTP check."
  fi
fi

echo "==> Verification complete."
