output "resource_group_name" {
  value = module.foundation.resource_group_name
}

output "aks_cluster_name" {
  value = module.aks.cluster_name
}

output "eventhub_kafka_bootstrap" {
  value = module.eventhub.kafka_bootstrap
}

output "databricks_workspace_url" {
  value = module.databricks.workspace_url
}

output "cosmos_cassandra_endpoint" {
  value = module.data.cosmos_endpoint
}

output "redis_hostname" {
  value = module.data.redis_hostname
}

output "monthly_budget_usd" {
  value = module.governance.monthly_budget_usd
}

output "portfolio_workloads" {
  value = {
    item_cost_ledger       = "Java/Spring + Temporal on AKS — item-cost-ledger-platform"
    supplier_golden_record = "Kafka CDC → Cosmos Cassandra API — supplier-golden-record-platform"
    location_cache         = "Redis read tier — location-reference-cache"
    negotiation_obs        = "ELK correlation patterns — supplier-negotiation-observability"
    planogram_pipelines    = "Airflow + Flink on AKS — microspace-planogram-platform"
    lakehouse              = "PySpark Delta on Databricks — streaming-lakehouse-platform"
    governed_mcp           = "Agent tools gateway — governed-mcp-gateway"
  }
}
