# Azure Database for MySQL Flexible Server - Primary
resource "azurerm_mysql_flexible_server" "primary" {
  name                   = "mysql-dolapo-primary-${var.suffix}"
  resource_group_name    = var.resource_group_name
  location               = var.location
  administrator_login    = var.admin_username
  administrator_password = var.admin_password
  sku_name               = "GP_Standard_D2ds_v4"
  version                = "8.0.21"
  backup_retention_days  = 7
  geo_redundant_backup_enabled = true

  storage {
    size_gb = 32
    iops    = 360
    auto_grow_enabled = true
  }

  delegated_subnet_id = var.db_subnet_id
  private_dns_zone_id = var.private_dns_zone_id

  tags = var.tags
}

# Read Replica in different AZ
resource "azurerm_mysql_flexible_server" "replica" {
  name                   = "mysql-dolapo-replica-${var.suffix}"
  resource_group_name    = var.resource_group_name
  location               = var.location
  source_server_id       = azurerm_mysql_flexible_server.primary.id
  sku_name               = "GP_Standard_D2ds_v4"
  version                = "8.0.21"
  create_mode            = "Replica"
  
  storage {
    size_gb = 32
    auto_grow_enabled = true
  }
  
  delegated_subnet_id = var.db_subnet_id_replica
  private_dns_zone_id = var.private_dns_zone_id
  
  tags = var.tags
  
  depends_on = [azurerm_mysql_flexible_server.primary]
}

# Create Database
resource "azurerm_mysql_flexible_database" "app" {
  name                = "bookreview_dolapo"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.primary.name
  charset             = "utf8mb4"
  collation           = "utf8mb4_unicode_ci"
}

# Configuration parameters
resource "azurerm_mysql_flexible_server_configuration" "charset" {
  name                = "character_set_server"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.primary.name
  value               = "utf8mb4"
}

resource "azurerm_mysql_flexible_server_configuration" "collation" {
  name                = "collation_server"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.primary.name
  value               = "utf8mb4_unicode_ci"
}

resource "azurerm_mysql_flexible_server_configuration" "timezone" {
  name                = "time_zone"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.primary.name
  value               = "-08:00" # West US timezone
}

resource "azurerm_mysql_flexible_server_configuration" "max_connections" {
  name                = "max_connections"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.primary.name
  value               = "500"
}

resource "azurerm_mysql_flexible_server_configuration" "innodb_buffer_pool_size" {
  name                = "innodb_buffer_pool_size"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.primary.name
  value               = "268435456" # 256MB
}