output "vnet_id" {
  value = azurerm_virtual_network.main.id
}

output "web_subnet_ids" {
  value = azurerm_subnet.web[*].id
}

output "app_subnet_ids" {
  value = azurerm_subnet.app[*].id
}

output "db_subnet_ids" {
  value = azurerm_subnet.db[*].id
}

output "bastion_subnet_id" {
  value = azurerm_subnet.bastion.id
}

output "web_lb_backend_pool_id" {
  value = azurerm_lb_backend_address_pool.web.id
}

output "app_lb_backend_pool_id" {
  value = azurerm_lb_backend_address_pool.app.id
}

output "web_lb_public_ip" {
  value = azurerm_public_ip.web_lb.ip_address
}

output "web_lb_fqdn" {
  value = azurerm_public_ip.web_lb.fqdn
}

output "app_lb_private_ip" {
  value = azurerm_lb.app.private_ip_address
}

output "private_dns_zone_id" {
  value = azurerm_private_dns_zone.mysql.id
}