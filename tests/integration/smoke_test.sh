#!/usr/bin/env bash
set -euo pipefail

TARGET_URL="${1:-http://localhost:8080}"

echo "==> Running integration smoke test against ${TARGET_URL}..."
STATUS_CODE="$(curl -s -o /dev/null -w "%{http_code}" "${TARGET_URL}")"

if [[ "${STATUS_CODE}" != "200" ]]; then
  echo "FAIL: Expected HTTP 200, got ${STATUS_CODE}" >&2
  exit 1
fi

echo "PASS: ${TARGET_URL} returned HTTP 200"
