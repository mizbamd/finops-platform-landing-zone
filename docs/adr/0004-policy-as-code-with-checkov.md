# ADR 0004: Policy-as-code with Checkov in CI

## Status
Accepted

## Context
Architecture review boards expect the same rigor for infrastructure PRs as application PRs:
formatting, validation, and security posture before merge.

## Decision
Every PR runs:

1. `terraform fmt -check`
2. `terraform validate` (init with `-backend=false`)
3. **Checkov** static analysis on all modules

Supplement with Azure Policy at runtime (`deny_public_ip`, required tags). Checkov catches
misconfigurations before apply; Azure Policy catches console drift.

## Consequences
- **Positive:** Parallels Java/Python CI in the portfolio — one quality bar for architects.
- **Negative:** Some Checkov rules require `checkov:skip` with documented justification for demo SKUs.
