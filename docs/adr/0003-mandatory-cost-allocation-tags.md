# ADR 0003: Mandatory cost-allocation tags

## Status
Accepted

## Context
$5.1M+ annual cloud savings at enterprise scale required FinOps governance: every resource must
roll up to cost center, owner, and platform domain for chargeback and rightsizing.

## Decision
All modules merge `modules/naming` standard tags before resource creation:

| Tag | Purpose |
|---|---|
| `cost-center` | P&L allocation (e.g. `CC-MERCH-PLATFORM`) |
| `environment` | dev / stage / prod |
| `owner` | Team DL |
| `platform-domain` | merchandising, supply-chain, analytics, data-ai |
| `finops-tier` | tier-0-critical, tier-1-standard, tier-2-lab |
| `managed-by` | `terraform` |
| `portfolio-repo` | `finops-platform-landing-zone` |

Azure Policy assignment (`require_tags`) denies resources missing `cost-center` in the resource group scope.

## Consequences
- **Positive:** Cost Management exports align with architecture domains; supports showback/chargeback.
- **Negative:** Tag changes require Terraform — no console tag drift without policy violation.
