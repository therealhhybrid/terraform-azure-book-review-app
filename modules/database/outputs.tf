output "primary_server_id" {
  value = azurerm_mysql_flexible_server.primary.id
}

output "primary_server_fqdn" {
  value = azurerm_mysql_flexible_server.primary.fqdn
}

output "replica_server_fqdn" {
  value = azurerm_mysql_flexible_server.replica.fqdn
}

output "database_name" {
  value = azurerm_mysql_flexible_database.app.name
}

output "admin_username" {
  value = azurerm_mysql_flexible_server.primary.administrator_login
}