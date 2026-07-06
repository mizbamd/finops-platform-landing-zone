# ADR 0001: Landing zone module boundaries

## Status
Accepted

## Context
Platform teams at Fortune-1 scale need a repeatable Azure footprint that hosts merchandising
keystone workloads (Spring Boot, Temporal, Kafka, Databricks lakehouse) without a monolithic
Terraform root that becomes impossible to review in architecture boards.

## Decision
Split infrastructure into composable modules with explicit contracts:

| Module | Owns | Consumed by |
|---|---|---|
| `foundation` | Resource group, FinOps tags | All modules |
| `networking` | VNet, AKS/data/PE subnets | `aks`, future VNet-injected Databricks |
| `governance` | Budgets, Azure Policy, FinOps action group | FinOps council |
| `observability` | Log Analytics, App Insights | `aks` OMS agent, OTLP export |
| `aks` | Kubernetes for Java/Temporal/Flink | Portfolio workload Helm charts |
| `eventhub` | Kafka-compatible topics | supplier-golden-record, item-cost-ledger |
| `databricks` | Lakehouse workspace | streaming-lakehouse-platform |
| `data` | Cosmos Cassandra API, Redis, Key Vault | cost ledger, location cache |

Environments (`dev` / `stage` / `prod`) compose modules — they do not embed resource logic.

## Consequences
- **Positive:** ADR-sized PRs per module; aligns with Area Tech Review Council gate pattern.
- **Positive:** Same module graph maps to banking/healthcare by changing `platform_domain` tags.
- **Negative:** Cross-module dependencies (AKS → observability workspace) require ordered applies.
