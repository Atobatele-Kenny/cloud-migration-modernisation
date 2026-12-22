variable "hub_vnet_id" { type = string }
variable "enable_hybrid_dns" { type = bool }
resource "azurerm_private_dns_zone_virtual_network_link" "hub" {
  count                 = var.enable_hybrid_dns ? 1 : 0
  name                  = "hub-resolver-link"
  resource_group_name   = var.resource_group
  private_dns_zone_name = azurerm_private_dns_zone.sql.name
  virtual_network_id    = var.hub_vnet_id
}
