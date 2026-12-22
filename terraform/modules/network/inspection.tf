variable "enable_inspection" {
  type    = bool
  default = false
}
resource "azurerm_subnet" "firewall" {
  count                = var.enable_inspection ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.hub_rg
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = ["10.100.1.0/26"]
}
resource "azurerm_public_ip" "firewall" {
  count               = var.enable_inspection ? 1 : 0
  name                = "pip-${var.prefix}-firewall"
  location            = var.location
  resource_group_name = var.hub_rg
  allocation_method   = "Static"
  sku                 = "Standard"
}
resource "azurerm_firewall" "inspection" {
  count               = var.enable_inspection ? 1 : 0
  name                = "afw-${var.prefix}"
  location            = var.location
  resource_group_name = var.hub_rg
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"
  ip_configuration {
    name                 = "primary"
    subnet_id            = azurerm_subnet.firewall[0].id
    public_ip_address_id = azurerm_public_ip.firewall[0].id
  }
}
resource "azurerm_firewall_application_rule_collection" "updates" {
  count               = var.enable_inspection ? 1 : 0
  name                = "approved-updates"
  azure_firewall_name = azurerm_firewall.inspection[0].name
  resource_group_name = var.hub_rg
  priority            = 100
  action              = "Allow"
  rule {
    name             = "ubuntu-updates"
    source_addresses = ["10.110.1.0/24"]
    target_fqdns     = ["archive.ubuntu.com", "security.ubuntu.com"]
    protocol {
      port = 443
      type = "Https"
    }
  }
}
resource "azurerm_route_table" "egress" {
  count               = var.enable_inspection ? 1 : 0
  name                = "rt-${var.prefix}-egress"
  location            = var.location
  resource_group_name = var.spoke_rg
  route {
    name                   = "internet-inspection"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.inspection[0].ip_configuration[0].private_ip_address
  }
}
resource "azurerm_subnet_route_table_association" "egress" {
  count          = var.enable_inspection ? 1 : 0
  subnet_id      = azurerm_subnet.app.id
  route_table_id = azurerm_route_table.egress[0].id
}
