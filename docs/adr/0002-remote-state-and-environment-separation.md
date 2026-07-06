# ADR 0002: Remote state and environment separation

## Status
Accepted

## Context
Multiple teams run `terraform apply` against shared platform subscriptions. Local state files
are unacceptable for audit and blast-radius control.

## Decision
- **Backend:** Azure Storage (`azurerm` backend) with per-environment state keys:
  - `finops-landing-zone/dev.terraform.tfstate`
  - `finops-landing-zone/stage.terraform.tfstate`
  - `finops-landing-zone/prod.terraform.tfstate`
- **CI:** `terraform init -backend=false` for `fmt` + `validate` only — no credentials in PR checks.
- **Apply:** Human or pipeline identity with RBAC scoped to environment resource groups.

## Consequences
- **Positive:** State locking prevents concurrent applies; FinOps can trace who changed budgets.
- **Negative:** Bootstrap requires one-time tfstate storage account provisioning (documented in README).
