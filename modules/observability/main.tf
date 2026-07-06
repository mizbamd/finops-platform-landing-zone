variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "prefix" { type = string }
variable "tags" { type = map(string) }

variable "retention_days" {
  type    = number
  default = 30
}

resource "azurerm_log_analytics_workspace" "platform" {
  name                = "log-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.retention_days
  tags                = var.tags
}

resource "azurerm_application_insights" "platform" {
  name                = "appi-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.platform.id
  application_type    = "other"
  tags                = var.tags
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.platform.id
}

output "application_insights_connection_string" {
  value     = azurerm_application_insights.platform.connection_string
  sensitive = true
}

output "otel_ingest_note" {
  value = "Spring Boot + Temporal workloads export OTLP to Azure Monitor / Grafana — see docs/WORKLOAD-MAP.md"
}
