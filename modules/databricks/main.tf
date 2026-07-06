variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "prefix" { type = string }
variable "tags" { type = map(string) }

variable "spark_version" {
  type    = string
  default = "3.5.0-scala2.12"
}

resource "azurerm_databricks_workspace" "lakehouse" {
  name                = "dbw-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "standard"
  tags                = var.tags
}

output "workspace_id" {
  value = azurerm_databricks_workspace.lakehouse.id
}

output "workspace_url" {
  value = azurerm_databricks_workspace.lakehouse.workspace_url
}

output "medallion_note" {
  value = "Bronze/silver/gold Delta tables for streaming-lakehouse-platform — supplier CDC, cost projections, AI feature store."
}
