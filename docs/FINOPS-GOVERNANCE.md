# FinOps governance

## Tag schema

Every resource inherits tags from `modules/naming`:

```hcl
cost-center     = "CC-MERCH-PLATFORM"
environment     = "dev | stage | prod"
owner           = "platform-architecture@example.com"
platform-domain = "merchandising"
finops-tier     = "tier-0-critical | tier-1-standard | tier-2-lab"
managed-by      = "terraform"
portfolio-repo  = "finops-platform-landing-zone"
```

## Budget workflow

1. `azurerm_consumption_budget_resource_group` sets monthly cap per environment.
2. Alerts at **80%** (optimize) and **100%** (escalate) to FinOps action group.
3. Architects rightsize AKS node pools, Event Hubs TUs, Cosmos RU before requesting cap increase.

## Policy assignments

| Policy | Effect |
|---|---|
| Require `cost-center` tag | Deny create without tag |
| Deny public IP on NICs | Force private ingress / PE pattern |

## Savings levers (architecture → FinOps)

| Lever | Module | Typical outcome |
|---|---|---|
| Right-size AKS pools | `aks` | Compute spend ↓ 20–35% |
| Event Hubs vs self-managed Kafka | `eventhub` | Ops overhead ↓ |
| Cosmos autoscale vs fixed RU | `data` | Pay for peak only |
| Databricks job clusters vs always-on | `databricks` | Analytics spend ↓ |
| Retention tuning | `observability` | Log ingest cost ↓ |

These patterns supported **$5.1M+ annual savings** at enterprise scale when embedded in review boards
and capacity planning — this repo codifies the guardrails.

## Chargeback report (example Kusto)

```kusto
AzureResourceGraph
| where tags.cost-center == "CC-MERCH-PLATFORM"
| summarize Cost=sum(costInBillingCurrency) by tags.platform-domain, resourceGroup
| order by Cost desc
```
