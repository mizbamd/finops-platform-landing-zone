terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-platform"
    storage_account_name = "sttfstateplatform"
    container_name       = "tfstate"
    key                  = "finops-landing-zone/dev.terraform.tfstate"
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = false
    }
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

module "foundation" {
  source = "../../modules/foundation"

  location        = var.location
  org             = var.org
  workload        = var.workload
  environment     = var.environment
  cost_center     = var.cost_center
  owner           = var.owner
  platform_domain = var.platform_domain
  finops_tier     = var.finops_tier
  extra_tags      = var.extra_tags
}

module "networking" {
  source = "../../modules/networking"

  resource_group_name = module.foundation.resource_group_name
  location            = module.foundation.location
  prefix              = module.foundation.prefix
  tags                = module.foundation.tags
}

module "governance" {
  source = "../../modules/governance"

  resource_group_name = module.foundation.resource_group_name
  location            = module.foundation.location
  prefix              = module.foundation.prefix
  tags                = module.foundation.tags
  subscription_id     = var.subscription_id
  monthly_budget_usd  = var.monthly_budget_usd
  budget_alert_emails = var.budget_alert_emails
}

module "observability" {
  source = "../../modules/observability"

  resource_group_name = module.foundation.resource_group_name
  location            = module.foundation.location
  prefix              = module.foundation.prefix
  tags                = module.foundation.tags
}

module "aks" {
  source = "../../modules/aks"

  resource_group_name        = module.foundation.resource_group_name
  location                   = module.foundation.location
  prefix                     = module.foundation.prefix
  tags                       = module.foundation.tags
  aks_subnet_id              = module.networking.aks_subnet_id
  log_analytics_workspace_id = module.observability.log_analytics_workspace_id
  node_count                 = var.aks_node_count
  vm_size                    = var.aks_vm_size
}

module "eventhub" {
  source = "../../modules/eventhub"

  resource_group_name = module.foundation.resource_group_name
  location            = module.foundation.location
  prefix              = module.foundation.prefix
  tags                = module.foundation.tags
  kafka_topics        = var.kafka_topics
}

module "databricks" {
  source = "../../modules/databricks"

  resource_group_name = module.foundation.resource_group_name
  location            = module.foundation.location
  prefix              = module.foundation.prefix
  tags                = module.foundation.tags
}

module "data" {
  source = "../../modules/data"

  resource_group_name = module.foundation.resource_group_name
  location            = module.foundation.location
  prefix              = module.foundation.prefix
  tags                = module.foundation.tags
}
