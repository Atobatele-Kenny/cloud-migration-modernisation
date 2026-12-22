terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
resource "azurerm_resource_group" "platform" {
  name     = "rg-${var.prefix}-connectivity"
  location = var.location
  tags     = local.tags
}
resource "azurerm_resource_group" "workload" {
  name     = "rg-${var.prefix}-workload"
  location = var.location
  tags     = local.tags
}
locals {
  tags = { environment = "migration-lab", owner = "platform-engineering", data_classification = "synthetic" }
}
module "network" {
  source            = "./modules/network"
  prefix            = var.prefix
  location          = var.location
  hub_rg            = azurerm_resource_group.platform.name
  spoke_rg          = azurerm_resource_group.workload.name
  enable_gateway    = var.enable_gateway
  enable_inspection = var.enable_inspection
  enable_hybrid_dns = var.enable_hybrid_dns
}
module "data" {
  source                = "./modules/data"
  prefix                = var.prefix
  location              = var.location
  resource_group        = azurerm_resource_group.workload.name
  subnet_id             = module.network.endpoint_subnet_id
  vnet_id               = module.network.spoke_id
  hub_vnet_id           = module.network.hub_id
  enable_hybrid_dns     = var.enable_hybrid_dns
  entra_admin_name      = var.entra_admin_name
  entra_admin_object_id = var.entra_admin_object_id
  tenant_id             = var.tenant_id
}
resource "azurerm_log_analytics_workspace" "audit" {
  name                = "law-${var.prefix}"
  location            = var.location
  resource_group_name = azurerm_resource_group.platform.name
  sku                 = "PerGB2018"
  retention_in_days   = 90
}
resource "azurerm_monitor_diagnostic_setting" "activity" {
  name                       = "migration-activity"
  target_resource_id         = "/subscriptions/${var.subscription_id}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.audit.id
  enabled_log {
    category = "Administrative"
  }
  enabled_log {
    category = "Security"
  }
  enabled_log {
    category = "Policy"
  }
}
resource "azurerm_role_assignment" "reader" {
  scope                = azurerm_resource_group.workload.id
  role_definition_name = "Reader"
  principal_id         = var.audit_group_object_id
}
output "workload_subnet_id" {
  value = module.network.workload_subnet_id
}
output "sql_fqdn" {
  value = module.data.fqdn
}
output "gateway_public_ip" {
  value = module.network.gateway_public_ip
}
