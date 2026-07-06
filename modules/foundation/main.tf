variable "location" {
  type    = string
  default = "eastus2"
}

variable "org" { type = string }
variable "workload" { type = string }
variable "environment" { type = string }
variable "cost_center" { type = string }
variable "owner" { type = string }
variable "platform_domain" { type = string }
variable "finops_tier" { type = string }
variable "extra_tags" {
  type    = map(string)
  default = {}
}

module "naming" {
  source          = "../naming"
  org             = var.org
  workload        = var.workload
  environment     = var.environment
  cost_center     = var.cost_center
  owner           = var.owner
  platform_domain = var.platform_domain
  finops_tier     = var.finops_tier
  extra_tags      = var.extra_tags
}

resource "azurerm_resource_group" "platform" {
  name     = "rg-${module.naming.prefix}-platform"
  location = var.location
  tags     = module.naming.standard_tags
}

output "resource_group_name" {
  value = azurerm_resource_group.platform.name
}

output "resource_group_id" {
  value = azurerm_resource_group.platform.id
}

output "location" {
  value = azurerm_resource_group.platform.location
}

output "tags" {
  value = module.naming.standard_tags
}

output "prefix" {
  value = module.naming.prefix
}
