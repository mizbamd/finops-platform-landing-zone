# finops-platform-landing-zone

[![CI](https://github.com/mizbamd/finops-platform-landing-zone/actions/workflows/ci.yml/badge.svg)](./.github/workflows/ci.yml)

> **Azure platform landing zone** with **FinOps governance baked into Terraform** — mandatory
> cost-allocation tags, consumption budgets, Azure Policy, and composable modules for the
> merchandising keystone stack. The IaC layer behind **$5.1M+ annual cloud savings** through
> architectural optimization, capacity management, and review-board standards.

Part of the [Enterprise Platform Reference Architecture](../README.md). **Azure only** — no AWS.
Wires infrastructure for Java/Spring, **Temporal**, **Kafka** (Event Hubs), **Databricks** Delta
lakehouse, **Cosmos Cassandra API**, **Redis**, **AKS**, **OpenTelemetry**, and **governed MCP**
workloads from the portfolio.

## FinOps layer cake

```
                    ┌─────────────────────────────────────────┐
                    │  G · GOVERNANCE & FINOPS                │
                    │  Budgets · Azure Policy · Tag enforcement│
                    └────────────────────┬────────────────────┘
         ┌───────────────────────────────┼───────────────────────────────┐
┌────────▼────────┐            ┌─────────▼─────────┐            ┌─────────▼─────────┐
│ F · WORKLOADS   │            │ E · OBSERVABILITY │            │ D · INTEGRATION   │
│ AKS             │            │ Log Analytics     │            │ Event Hubs (Kafka)│
│ Spring/Temporal │◄──OTLP────►│ App Insights      │            │ GraphQL/REST      │
│ Flink/Airflow   │            │ Grafana-ready     │            │ governed-mcp      │
└────────┬────────┘            └───────────────────┘            └─────────┬─────────┘
         └────────────────────────┬───────────────────────────────────────┘
                    ┌─────────────▼─────────────┐
                    │ C · DATA & LAKEHOUSE        │
                    │ Cosmos Cassandra · Redis    │
                    │ Databricks + Delta Lake   │
                    └─────────────┬───────────────┘
                    ┌─────────────▼─────────────┐
                    │ B · NETWORK  →  A · FOUNDATION │
                    └─────────────────────────────┘
```

## Module map

| Module | Proves |
|---|---|
| `foundation` | Resource group + FinOps tag schema |
| `networking` | VNet, AKS/data/private-endpoint subnets |
| `governance` | Monthly budgets, Azure Policy, FinOps alerts |
| `observability` | Log Analytics + App Insights for OTLP ingest |
| `aks` | Spring Boot, Temporal, Flink, Airflow workers |
| `eventhub` | Kafka-compatible topics (`cost.facts`, `supplier.cdc`, …) |
| `databricks` | Medallion lakehouse for PySpark/Delta |
| `data` | Cosmos Cassandra API, Redis, Key Vault |

## Portfolio wiring

```mermaid
%%{init: {
  'theme': 'base',
  'themeVariables': {
    'primaryColor': '#E8F4FC',
    'primaryBorderColor': '#0078D4',
    'secondaryColor': '#E6F7F3',
    'secondaryBorderColor': '#00B294',
    'tertiaryColor': '#FFF8E6',
    'tertiaryBorderColor': '#FFB900',
    'lineColor': '#605E5C'
  }
}}%%
flowchart LR
  subgraph FINOPS["◆ FinOps guardrails ◆"]
    T[tags] --- B[budgets] --- P[policy]
  end
  FINOPS -.-> AKS["AKS\nledger · pricing · planogram"]
  FINOPS -.-> EH["Event Hubs\nsupplier · cost streams"]
  FINOPS -.-> DBW["Databricks\nlakehouse"]
  EH --> AKS
  EH --> DBW
  AKS --> COS[("Cosmos\nCassandra")]
  AKS --> RED[("Redis\ncache")]
```

Full workload table: [`docs/WORKLOAD-MAP.md`](docs/WORKLOAD-MAP.md).

## Run (validate locally — no Azure subscription required)

```bash
chmod +x scripts/validate.sh
./scripts/validate.sh
```

## Deploy (requires Azure credentials)

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars   # set subscription_id
terraform init
terraform plan
# terraform apply   # after ATRC / FinOps approval
```

## CI

Every PR: `terraform fmt` · `validate` · **Checkov** policy scan.

## Documentation

| Doc | Contents |
|---|---|
| [`docs/SYSTEM-DESIGN.md`](docs/SYSTEM-DESIGN.md) | Layer cake, spoke map, capacity |
| [`docs/FINOPS-GOVERNANCE.md`](docs/FINOPS-GOVERNANCE.md) | Tags, budgets, savings levers |
| [`docs/WORKLOAD-MAP.md`](docs/WORKLOAD-MAP.md) | Portfolio repo → Azure mapping |
| [`docs/INDUSTRY-APPLICABILITY.md`](docs/INDUSTRY-APPLICABILITY.md) | Banking, healthcare, insurance |
| [`docs/adr/`](docs/adr/) | Module boundaries, state, tags, Checkov |

## Toolbox demonstrated

`Terraform` · `Azure` · `AKS` · `Event Hubs` · `Databricks` · `Delta Lake` · `Cosmos DB (Cassandra API)` ·
`Redis` · `Kafka` · `Java/Spring Boot` · `Temporal` · `Flink` · `Airflow` · `OpenTelemetry` ·
`Checkov` · `TOGAF` (executable EA via ADRs)
