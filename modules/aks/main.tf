variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "prefix" { type = string }
variable "tags" { type = map(string) }
variable "aks_subnet_id" { type = string }

variable "kubernetes_version" {
  type    = string
  default = "1.29"
}

variable "node_count" {
  type    = number
  default = 3
}

variable "vm_size" {
  type        = string
  description = "AKS system node pool — sized for Spring Boot, Temporal workers, Flink task managers."
  default     = "Standard_D4s_v5"
}

variable "log_analytics_workspace_id" {
  type        = string
  default     = null
  description = "When set, enables Container Insights via OMS agent."
}

resource "azurerm_kubernetes_cluster" "platform" {
  name                = "aks-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.prefix
  kubernetes_version  = var.kubernetes_version
  tags                = var.tags

  default_node_pool {
    name            = "sys"
    vm_size         = var.vm_size
    node_count      = var.node_count
    vnet_subnet_id  = var.aks_subnet_id
    os_disk_size_gb = 128
    tags            = var.tags
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure"
    load_balancer_sku = "standard"
    service_cidr      = "10.41.0.0/16"
    dns_service_ip    = "10.41.0.10"
  }

  dynamic "oms_agent" {
    for_each = var.log_analytics_workspace_id == null ? [] : [1]
    content {
      log_analytics_workspace_id = var.log_analytics_workspace_id
    }
  }

  lifecycle {
    ignore_changes = [default_node_pool[0].node_count]
  }
}

output "cluster_id" {
  value = azurerm_kubernetes_cluster.platform.id
}

output "cluster_name" {
  value = azurerm_kubernetes_cluster.platform.name
}

output "kube_config_host" {
  value     = azurerm_kubernetes_cluster.platform.kube_config[0].host
  sensitive = true
}
