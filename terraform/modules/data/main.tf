variable "prefix" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "subnet_id" { type = string }
variable "vnet_id" { type = string }
variable "entra_admin_name" { type = string }
variable "entra_admin_object_id" { type = string }
variable "tenant_id" { type = string }
resource "azurerm_mssql_server" "target" {
  name                          = "sql-${var.prefix}"
  resource_group_name           = var.resource_group
  location                      = var.location
  version                       = "12.0"
  minimum_tls_version           = "1.2"
  public_network_access_enabled = false
  azuread_administrator {
    login_username              = var.entra_admin_name
    object_id                   = var.entra_admin_object_id
    tenant_id                   = var.tenant_id
    azuread_authentication_only = true
  }
}
resource "azurerm_mssql_database" "target" {
  name      = "migration-target"
  server_id = azurerm_mssql_server.target.id
  sku_name  = "S0"
}
resource "azurerm_private_dns_zone" "sql" {
  name                = "privatelink.database.windows.net"
  resource_group_name = var.resource_group
}
resource "azurerm_private_dns_zone_virtual_network_link" "sql" {
  name                  = "workload-link"
  resource_group_name   = var.resource_group
  private_dns_zone_name = azurerm_private_dns_zone.sql.name
  virtual_network_id    = var.vnet_id
}
resource "azurerm_private_endpoint" "sql" {
  name                = "pe-${var.prefix}-sql"
  location            = var.location
  resource_group_name = var.resource_group
  subnet_id           = var.subnet_id
  private_service_connection {
    name                           = "sql"
    private_connection_resource_id = azurerm_mssql_server.target.id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "sql"
    private_dns_zone_ids = [azurerm_private_dns_zone.sql.id]
  }
}
output "fqdn" { value = azurerm_mssql_server.target.fully_qualified_domain_name }

output "database_id" { value = azurerm_mssql_database.target.id }
