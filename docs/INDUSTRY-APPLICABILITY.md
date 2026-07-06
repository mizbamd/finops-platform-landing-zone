# Industry applicability

The landing zone is **domain-agnostic** — Azure resources and FinOps tags stay constant; only
workload names and `platform_domain` change.

| Your portfolio pattern | Banking | Healthcare | Insurance |
|---|---|---|---|
| Event Hubs (Kafka) | Payment settlement stream | Claims adjudication feed | Policy premium CDC |
| Cosmos Cassandra API | Ledger event store | Clinical audit trail | Policy version history |
| Redis read tier | Account balance cache | Provider directory cache | Agent roster cache |
| Databricks Delta | Fraud feature store | Population health aggregates | Actuarial features |
| Temporal on AKS | Payment SAGA | Prior-auth workflow | Endorsement workflow |
| Governed MCP | Trader copilot (HITL) | Clinical doc agent (HIPAA) | Underwriting agent |

**No AWS** — Azure primary (matches Azure AI Engineer + Agentic AI certs); GCP modules can be a
future sibling repo for hybrid enterprises.
