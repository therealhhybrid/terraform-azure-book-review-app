# Web Tier VMs
resource "azurerm_network_interface" "web" {
  count               = var.web_vm_count
  name                = "nic-web-dolapo-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.web_subnet_ids[count.index % length(var.web_subnet_ids)]
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "web" {
  count                 = var.web_vm_count
  name                  = "vm-web-dolapo-${count.index + 1}"
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.web_vm_size
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  disable_password_authentication = false
  network_interface_ids = [azurerm_network_interface.web[count.index].id]
  tags                  = var.tags

  os_disk {
    name                 = "osdisk-web-dolapo-${count.index + 1}"
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = 64
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(templatefile("${path.module}/../../scripts/install_frontend.sh", {
    app_lb_ip = var.app_lb_ip,
    app_name  = "BookReviewDolapo"
  }))
}

# Add VMs to Load Balancer Backend Pool
resource "azurerm_network_interface_backend_address_pool_association" "web" {
  count                   = var.web_vm_count
  network_interface_id    = azurerm_network_interface.web[count.index].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = var.web_lb_backend_pool_id
}

# App Tier VMs
resource "azurerm_network_interface" "app" {
  count               = var.app_vm_count
  name                = "nic-app-dolapo-${count.index + 1}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.app_subnet_ids[count.index % length(var.app_subnet_ids)]
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "app" {
  count                 = var.app_vm_count
  name                  = "vm-app-dolapo-${count.index + 1}"
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.app_vm_size
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  disable_password_authentication = false
  network_interface_ids = [azurerm_network_interface.app[count.index].id]
  tags                  = var.tags

  os_disk {
    name                 = "osdisk-app-dolapo-${count.index + 1}"
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = 64
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(templatefile("${path.module}/../../scripts/install_backend.sh", {
    db_host     = var.db_host,
    db_name     = var.db_name,
    db_user     = var.db_user,
    db_password = var.db_password,
    app_lb_ip   = var.app_lb_ip,
    app_name    = "BookReviewDolapo"
  }))
}

# Add App VMs to Internal Load Balancer
resource "azurerm_network_interface_backend_address_pool_association" "app" {
  count                   = var.app_vm_count
  network_interface_id    = azurerm_network_interface.app[count.index].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = var.app_lb_backend_pool_id
}

# Bastion Host for Secure Access to Private VMs
resource "azurerm_public_ip" "bastion" {
  name                = "pip-bastion-dolapo"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_bastion_host" "main" {
  name                = "bastion-dolapo-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                 = "configuration"
    subnet_id            = var.bastion_subnet_id
    public_ip_address_id = azurerm_public_ip.bastion.id
  }
}

