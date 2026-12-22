variable "enable_application_vm" {
  type    = bool
  default = false
}
variable "application_ssh_public_key" {
  type    = string
  default = null
}
resource "azurerm_network_interface" "application" {
  count               = var.enable_application_vm ? 1 : 0
  name                = "nic-${var.prefix}-app"
  location            = var.location
  resource_group_name = azurerm_resource_group.workload.name
  ip_configuration {
    name                          = "private"
    subnet_id                     = module.network.workload_subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}
resource "azurerm_linux_virtual_machine" "application" {
  count                           = var.enable_application_vm ? 1 : 0
  name                            = "vm-${var.prefix}-app"
  resource_group_name             = azurerm_resource_group.workload.name
  location                        = var.location
  size                            = "Standard_B2s"
  admin_username                  = "migrationadmin"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.application[0].id]
  admin_ssh_key {
    username   = "migrationadmin"
    public_key = var.application_ssh_public_key
  }
  identity {
    type = "SystemAssigned"
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  lifecycle {
    precondition {
      condition     = var.application_ssh_public_key != null
      error_message = "Supply an approved SSH public key when enabling compute."
    }
  }
}
