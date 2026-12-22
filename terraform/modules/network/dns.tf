variable "enable_hybrid_dns" {
  type    = bool
  default = false
}
resource "azurerm_subnet" "resolver" {
  count                = var.enable_hybrid_dns ? 1 : 0
  name                 = "dns-inbound"
  resource_group_name  = var.hub_rg
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = ["10.100.2.0/28"]
  delegation {
    name = "dns-resolver"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}
resource "azurerm_private_dns_resolver" "hub" {
  count               = var.enable_hybrid_dns ? 1 : 0
  name                = "dnsr-${var.prefix}"
  resource_group_name = var.hub_rg
  location            = var.location
  virtual_network_id  = azurerm_virtual_network.hub.id
}
resource "azurerm_private_dns_resolver_inbound_endpoint" "hub" {
  count                   = var.enable_hybrid_dns ? 1 : 0
  name                    = "inbound"
  private_dns_resolver_id = azurerm_private_dns_resolver.hub[0].id
  location                = var.location
  ip_configurations {
    private_ip_allocation_method = "Dynamic"
    subnet_id                    = azurerm_subnet.resolver[0].id
  }
}
output "hub_id" { value = azurerm_virtual_network.hub.id }
output "resolver_ip" { value = try(azurerm_private_dns_resolver_inbound_endpoint.hub[0].ip_configurations[0].private_ip_address, null) }
