variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "prefix" { type = string }
variable "tags" { type = map(string) }

variable "monthly_budget_usd" {
  type        = number
  description = "Monthly spend cap for the platform resource group."
  default     = 25000
}

variable "budget_alert_emails" {
  type        = list(string)
  description = "FinOps distribution list for budget thresholds."
  default     = ["finops-platform@example.com"]
}

variable "subscription_id" {
  type        = string
  description = "Target subscription — used for policy assignment scope."
}

resource "azurerm_consumption_budget_resource_group" "platform" {
  name              = "budget-${var.prefix}"
  resource_group_id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}"

  amount     = var.monthly_budget_usd
  time_grain = "Monthly"

  time_period {
    start_date = "2026-01-01T00:00:00Z"
    end_date   = "2027-12-31T23:59:59Z"
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    contact_emails = var.budget_alert_emails
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    contact_emails = var.budget_alert_emails
  }
}

resource "azurerm_resource_group_policy_assignment" "require_tags" {
  name                 = "assign-require-finops-tags"
  resource_group_id    = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/871b6d14-10aa-478d-b590-944fbaaec850"

  parameters = jsonencode({
    tagName = {
      value = "cost-center"
    }
  })
}

resource "azurerm_resource_group_policy_assignment" "deny_public_ip" {
  name                 = "assign-deny-public-ip"
  resource_group_id    = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/6c112d4e-5bc7-47ae-b041-5c3bd0acf988"
}

resource "azurerm_monitor_action_group" "finops" {
  name                = "ag-${var.prefix}-finops"
  resource_group_name = var.resource_group_name
  short_name          = "finops"

  dynamic "email_receiver" {
    for_each = var.budget_alert_emails
    content {
      name          = "finops-${email_receiver.key}"
      email_address = email_receiver.value
    }
  }

  tags = var.tags
}

output "finops_action_group_id" {
  value = azurerm_monitor_action_group.finops.id
}

output "monthly_budget_usd" {
  value = var.monthly_budget_usd
}
