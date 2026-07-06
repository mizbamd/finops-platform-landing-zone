# System Design: FinOps Platform Landing Zone (Azure)

## 1. Problem

Encode **FinOps governance and platform standards in IaC** so architects cannot deploy
merchandising keystone workloads without cost tags, budgets, and policy guardrails — the
infrastructure layer behind **$5.1M+ annual cloud savings** through architectural optimization
and capacity management.

## 2. Non-functional targets

| Concern | Target |
|---|---|
| Cost visibility | 100% resources tagged `cost-center`, `owner`, `platform-domain` |
| Budget alerting | 80% and 100% monthly thresholds → FinOps action group |
| Streaming | Event Hubs Kafka API — 50K+ TPS path for cost/supplier topics |
| Compute | AKS for Spring Boot, Temporal, Flink, Airflow workers |
| Data | Cosmos Cassandra API (event store) + Redis (location/cost read tier) |
| Analytics | Databricks Delta medallion (bronze/silver/gold) |
| Observability | Log Analytics + App Insights + OTLP from Java workloads |
| Policy | Azure Policy + Checkov on every PR |

## 3. FinOps layer cake (unique view)

This repo uses a **vertical FinOps layer model** — governance wraps every layer below.

```
                    ┌─────────────────────────────────────────┐
                    │  G · GOVERNANCE & FINOPS                │
                    │  Budgets · Azure Policy · Tag enforcement│
                    └────────────────────┬────────────────────┘
                                         │ wraps
         ┌───────────────────────────────┼───────────────────────────────┐
         │                               │                               │
┌────────▼────────┐            ┌─────────▼─────────┐            ┌─────────▼─────────┐
│ F · WORKLOADS   │            │ E · OBSERVABILITY │            │ D · INTEGRATION   │
│ AKS             │            │ Log Analytics     │            │ Event Hubs (Kafka)│
│ Spring/Temporal │◄──OTLP────►│ App Insights      │            │ GraphQL/REST ingress│
│ Flink/Airflow   │            │ Grafana (optional)│            │ governed-mcp-gateway│
└────────┬────────┘            └───────────────────┘            └─────────┬─────────┘
         │                                                                │
         └────────────────────────┬───────────────────────────────────────┘
                                  │
                    ┌─────────────▼─────────────┐
                    │ C · DATA & LAKEHOUSE        │
                    │ Cosmos Cassandra API        │
                    │ Redis Cache                 │
                    │ Databricks + Delta Lake   │
                    └─────────────┬───────────────┘
                                  │
                    ┌─────────────▼─────────────┐
                    │ B · NETWORK                 │
                    │ VNet · AKS / data / PE subs │
                    └─────────────┬───────────────┘
                                  │
                    ┌─────────────▼─────────────┐
                    │ A · FOUNDATION              │
                    │ Resource group · naming     │
                    └─────────────────────────────┘
```

## 4. Portfolio wiring (spoke map)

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
    'lineColor': '#605E5C',
    'fontFamily': 'Segoe UI, system-ui, sans-serif'
  }
}}%%
flowchart TB
  subgraph GOV["◆ FINOPS GOVERNANCE ◆"]
    tags["Mandatory tags"]
    budget["Consumption budget"]
    policy["Azure Policy"]
  end

  subgraph AKS["AKS — Java · Temporal · Flink"]
    ledger["item-cost-ledger-platform"]
    pricing["pricing-orchestration"]
    planogram["microspace-planogram-platform"]
  end

  subgraph STREAM["Event Hubs — Kafka API"]
    supplier["supplier-golden-record-platform"]
    neg["supplier-negotiation-observability"]
  end

  subgraph DATA["Data plane"]
    cosmos[("Cosmos Cassandra API")]
    redis[("Redis Cache")]
    dbw["Databricks Delta — streaming-lakehouse-platform"]
  end

  subgraph EDGE["Edge & agents"]
    mcp["governed-mcp-gateway"]
    rag["agentic-rag-engine"]
  end

  GOV -.-> AKS & STREAM & DATA
  supplier --> STREAM
  ledger --> STREAM
  ledger --> cosmos
  ledger --> redis
  STREAM --> dbw
  mcp --> ledger
  rag --> dbw
```

## 5. Capacity sketch (dev environment)

| Component | Dev sizing | Production scaling lever |
|---|---|---|
| AKS | 3 × `Standard_D4s_v5` | Cluster autoscaler + dedicated node pools per tier |
| Event Hubs | Standard, 1 TU | Partition count + dedicated cluster |
| Cosmos Cassandra | 400 RU/s keyspace | Autoscale + multi-region |
| Redis | Standard C1 | Premium + clustering for location cache |
| Databricks | Standard SKU | Premium + VNet injection for prod |

## 6. Environment promotion

```
dev  ──plan/apply──►  stage  ──ATRC gate──►  prod
         │                              │
         └── Checkov + fmt + validate ──┘
```

## 7. Industry applicability

Same landing zone modules; change `platform_domain` and topic names:

| Industry | `platform_domain` | Example topic |
|---|---|---|
| Retail | merchandising | `cost.facts` |
| Banking | payments-core | `settlement.events` |
| Healthcare | claims-platform | `adjudication.facts` |
| Insurance | policy-admin | `premium.cdc` |

See [`INDUSTRY-APPLICABILITY.md`](INDUSTRY-APPLICABILITY.md).
