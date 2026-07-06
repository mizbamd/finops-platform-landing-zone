variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "prefix" { type = string }
variable "tags" { type = map(string) }

variable "cosmos_throughput" {
  type    = number
  default = 400
}

variable "redis_capacity" {
  type    = number
  default = 1
}

resource "azurerm_cosmosdb_account" "cassandra_api" {
  name                = "cosmos-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"
  tags                = var.tags

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }

  capabilities {
    name = "EnableCassandra"
  }
}

resource "azurerm_cosmosdb_cassandra_keyspace" "retail" {
  name                = "retail_keystone"
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.cassandra_api.name
  throughput          = var.cosmos_throughput
}

resource "azurerm_redis_cache" "location_cost_cache" {
  name                = "redis-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  capacity            = var.redis_capacity
  family              = "C"
  sku_name            = "Standard"
  minimum_tls_version = "1.2"
  tags                = var.tags
}

resource "azurerm_key_vault" "platform" {
  name                = "kv-${substr(replace(var.prefix, "-", ""), 0, 20)}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"
  tags                = var.tags

  soft_delete_retention_days = 7
  purge_protection_enabled   = var.tags["environment"] == "prod"
}

data "azurerm_client_config" "current" {}

output "cosmos_endpoint" {
  value = azurerm_cosmosdb_account.cassandra_api.endpoint
}

output "redis_hostname" {
  value = azurerm_redis_cache.location_cost_cache.hostname
}

output "key_vault_uri" {
  value = azurerm_key_vault.platform.vault_uri
}
