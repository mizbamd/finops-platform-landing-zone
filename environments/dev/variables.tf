variable "subscription_id" {
  type        = string
  description = "Azure subscription ID for policy assignment and budgets."
}

variable "location" {
  type    = string
  default = "eastus2"
}

variable "org" {
  type    = string
  default = "retail-platform"
}

variable "workload" {
  type    = string
  default = "merchandising-keystone"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "cost_center" {
  type    = string
  default = "CC-MERCH-PLATFORM"
}

variable "owner" {
  type    = string
  default = "platform-architecture@example.com"
}

variable "platform_domain" {
  type    = string
  default = "merchandising"
}

variable "finops_tier" {
  type    = string
  default = "tier-1-standard"
}

variable "extra_tags" {
  type    = map(string)
  default = {}
}

variable "monthly_budget_usd" {
  type    = number
  default = 25000
}

variable "budget_alert_emails" {
  type    = list(string)
  default = ["finops-platform@example.com"]
}

variable "aks_node_count" {
  type    = number
  default = 3
}

variable "aks_vm_size" {
  type    = string
  default = "Standard_D4s_v5"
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
}
