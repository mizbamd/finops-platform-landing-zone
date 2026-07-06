# Workload map — portfolio repos on this landing zone

| Portfolio repo | Azure resource | Runtime |
|---|---|---|
| [item-cost-ledger-platform](https://github.com/mizbamd/item-cost-ledger-platform) | AKS + Cosmos Cassandra API + Event Hubs | Java/Spring Boot, Temporal, GraphQL, OpenTelemetry |
| [supplier-golden-record-platform](https://github.com/mizbamd/supplier-golden-record-platform) | Event Hubs + Cosmos Cassandra API | Kafka CDC, Cassandra event store |
| [location-reference-cache](https://github.com/mizbamd/location-reference-cache) | Azure Cache for Redis | Spring Boot read-through cache |
| [supplier-negotiation-observability](https://github.com/mizbamd/supplier-negotiation-observability) | Log Analytics / optional ELK on AKS | Java, Elasticsearch patterns, regulated redaction |
| [microspace-planogram-platform](https://github.com/mizbamd/microspace-planogram-platform) | AKS (Airflow + Flink operators) | Airflow, Flink, Cassandra |
| [streaming-lakehouse-platform](https://github.com/mizbamd/streaming-lakehouse-platform) | Databricks + Event Hubs | PySpark, Delta Lake, Kafka ingest |
| [pricing-orchestration](https://github.com/mizbamd/pricing-orchestration) | AKS | Java/Spring, choreography SAGA |
| [governed-mcp-gateway](https://github.com/mizbamd/governed-mcp-gateway) | AKS or Container Apps | Java + Python MCP, HITL audit |
| [agentic-rag-engine](https://github.com/mizbamd/agentic-rag-engine) | AKS + Databricks feature store | Python/FastAPI, LangGraph |
| [payments-modernization-platform](https://github.com/mizbamd/payments-modernization-platform) | AKS + Event Hubs | Strangler Fig, CQRS, SAGA |

## OpenTelemetry path

```
Spring Boot / Temporal worker (AKS)
  → OTLP exporter
  → Azure Monitor / App Insights
  → Grafana dashboards (projection lag, negotiation SLOs)
```

Mirrors the Jaeger walkthrough in `item-cost-ledger-platform` — Azure-native in production.

## Kafka topic contract (Event Hubs)

| Topic | Producers | Consumers |
|---|---|---|
| `cost.facts` | supplier-golden-record ACL | item-cost-ledger Temporal starter |
| `cost.events` | item-cost-ledger | streaming-lakehouse bronze |
| `supplier.cdc` | MDM golden record | structured-streaming-retail-slo |
| `negotiation.events` | negotiation observability | cost workflow triggers |
| `planogram.facts` | microspace-planogram | analytics gold tables |

## Helm deployment (reference)

See [`k8s/overlays/keystone-workloads.yaml`](../k8s/overlays/keystone-workloads.yaml) for
namespace labels and FinOps tag annotations expected on every deployment.
