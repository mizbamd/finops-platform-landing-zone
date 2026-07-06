variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "prefix" { type = string }
variable "tags" { type = map(string) }

variable "eventhub_sku" {
  type    = string
  default = "Standard"
}

variable "kafka_topics" {
  type = list(string)
  default = [
    "cost.facts",
    "cost.events",
    "supplier.cdc",
    "negotiation.events",
    "planogram.facts",
  ]
  description = "Kafka-compatible topics for retail keystone platform (Event Hubs)."
}

resource "azurerm_eventhub_namespace" "streaming" {
  name                = "ehns-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.eventhub_sku
  capacity            = 1
  tags                = var.tags
}

resource "azurerm_eventhub" "platform" {
  for_each            = toset(var.kafka_topics)
  name                = replace(each.value, ".", "-")
  namespace_name      = azurerm_eventhub_namespace.streaming.name
  resource_group_name = var.resource_group_name
  partition_count     = 4
  message_retention   = 7
}

output "namespace_id" {
  value = azurerm_eventhub_namespace.streaming.id
}

output "namespace_name" {
  value = azurerm_eventhub_namespace.streaming.name
}

output "kafka_bootstrap" {
  value = "${azurerm_eventhub_namespace.streaming.name}.servicebus.windows.net:9093"
}

output "topic_names" {
  value = [for hub in azurerm_eventhub.platform : hub.name]
}
