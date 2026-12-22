variable "remote_gateway_ip" {
  type    = string
  default = null
}
variable "vpn_shared_key" {
  type      = string
  sensitive = true
  default   = null
}
resource "azurerm_local_network_gateway" "source" {
  count               = var.enable_gateway && var.remote_gateway_ip != null ? 1 : 0
  name                = "lng-${var.prefix}-source"
  resource_group_name = azurerm_resource_group.platform.name
  location            = var.location
  gateway_address     = var.remote_gateway_ip
  address_space       = ["172.20.0.0/16"]
}
resource "azurerm_virtual_network_gateway_connection" "source" {
  count                      = var.enable_gateway && var.remote_gateway_ip != null ? 1 : 0
  name                       = "conn-${var.prefix}-source"
  location                   = var.location
  resource_group_name        = azurerm_resource_group.platform.name
  type                       = "IPsec"
  virtual_network_gateway_id = module.network.gateway_id
  local_network_gateway_id   = azurerm_local_network_gateway.source[0].id
  shared_key                 = var.vpn_shared_key
  connection_protocol        = "IKEv2"
  lifecycle {
    precondition {
      condition     = var.vpn_shared_key != null
      error_message = "Supply a securely managed shared key before creating the connection."
    }
  }
}
