#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_DIR="${ROOT}/environments/dev"

echo "==> terraform fmt -check"
terraform -chdir="${ENV_DIR}" fmt -check -recursive

echo "==> terraform init (no backend)"
terraform -chdir="${ENV_DIR}" init -backend=false -input=false

echo "==> terraform validate"
terraform -chdir="${ENV_DIR}" validate

if command -v checkov >/dev/null 2>&1; then
  echo "==> checkov"
  checkov -d "${ROOT}" --quiet --framework terraform
else
  echo "==> checkov not installed — skip (CI runs Checkov)"
fi

echo "OK: fmt, validate passed"
