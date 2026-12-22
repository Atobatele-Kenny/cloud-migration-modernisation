variable "prefix" { type = string }
variable "location" { type = string }
variable "hub_rg" { type = string }
variable "spoke_rg" { type = string }
variable "enable_gateway" { type = bool }
resource "azurerm_virtual_network" "hub" {
  name                = "vnet-${var.prefix}-hub"
  location            = var.location
  resource_group_name = var.hub_rg
  address_space       = ["10.100.0.0/16"]
}
resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-${var.prefix}-spoke"
  location            = var.location
  resource_group_name = var.spoke_rg
  address_space       = ["10.110.0.0/16"]
}
resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = var.hub_rg
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = ["10.100.0.0/27"]
}
resource "azurerm_subnet" "app" {
  name                 = "application"
  resource_group_name  = var.spoke_rg
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = ["10.110.1.0/24"]
}
resource "azurerm_subnet" "endpoint" {
  name                 = "private-endpoints"
  resource_group_name  = var.spoke_rg
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = ["10.110.2.0/24"]
}
resource "azurerm_network_security_group" "app" {
  name                = "nsg-${var.prefix}-app"
  location            = var.location
  resource_group_name = var.spoke_rg
  security_rule {
    name                       = "AllowHybridHTTPS"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "172.20.0.0/16"
    destination_address_prefix = "10.110.1.0/24"
  }
  security_rule {
    name                       = "DenyOtherInbound"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}
resource "azurerm_public_ip" "gateway" {
  count               = var.enable_gateway ? 1 : 0
  name                = "pip-${var.prefix}-vpn"
  location            = var.location
  resource_group_name = var.hub_rg
  allocation_method   = "Static"
  sku                 = "Standard"
}
resource "azurerm_virtual_network_gateway" "vpn" {
  count               = var.enable_gateway ? 1 : 0
  name                = "vgw-${var.prefix}"
  location            = var.location
  resource_group_name = var.hub_rg
  type                = "Vpn"
  vpn_type            = "RouteBased"
  sku                 = "VpnGw1AZ"
  active_active       = false
  ip_configuration {
    public_ip_address_id          = azurerm_public_ip.gateway[0].id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway.id
  }
}
resource "azurerm_virtual_network_peering" "hub_spoke" {
  name                      = "hub-to-spoke"
  resource_group_name       = var.hub_rg
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.spoke.id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = var.enable_gateway
  depends_on                = [azurerm_virtual_network_gateway.vpn]
}
resource "azurerm_virtual_network_peering" "spoke_hub" {
  name                      = "spoke-to-hub"
  resource_group_name       = var.spoke_rg
  virtual_network_name      = azurerm_virtual_network.spoke.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  allow_forwarded_traffic   = true
  use_remote_gateways       = var.enable_gateway
  depends_on                = [azurerm_virtual_network_peering.hub_spoke]
}
output "spoke_id" { value = azurerm_virtual_network.spoke.id }
output "endpoint_subnet_id" { value = azurerm_subnet.endpoint.id }
output "workload_subnet_id" { value = azurerm_subnet.app.id }
output "gateway_public_ip" { value = try(azurerm_public_ip.gateway[0].ip_address, null) }

output "gateway_id" { value = try(azurerm_virtual_network_gateway.vpn[0].id, null) }
