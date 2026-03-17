terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~>3.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~>4.0"
    }
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

# Random string for unique naming
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-bookreview-dolapo-${random_string.suffix.result}"
  location = var.location
  tags     = var.tags
}

module "networking" {
  source = "./modules/networking"

  suffix              = random_string.suffix.result
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  vnet_address_space  = var.vnet_address_space
  web_subnet_prefixes = var.web_subnet_prefixes
  app_subnet_prefixes = var.app_subnet_prefixes
  db_subnet_prefixes  = var.db_subnet_prefixes
  tags                = var.tags
}

module "database" {
  source = "./modules/database"

  suffix                = random_string.suffix.result
  resource_group_name   = azurerm_resource_group.main.name
  location              = azurerm_resource_group.main.location
  admin_username        = var.db_admin_username
  admin_password        = var.db_admin_password
  db_subnet_id          = module.networking.db_subnet_ids[0]
  db_subnet_id_replica  = module.networking.db_subnet_ids[1]
  private_dns_zone_id   = module.networking.private_dns_zone_id
  tags                  = var.tags

  depends_on = [module.networking]
}

module "compute" {
  source = "./modules/compute"

  suffix                 = random_string.suffix.result
  resource_group_name    = azurerm_resource_group.main.name
  location               = azurerm_resource_group.main.location
  admin_username         = var.admin_username
  admin_password         = var.admin_password
  web_subnet_ids         = module.networking.web_subnet_ids
  app_subnet_ids         = module.networking.app_subnet_ids
  bastion_subnet_id      = module.networking.bastion_subnet_id
  web_lb_backend_pool_id = module.networking.web_lb_backend_pool_id
  app_lb_backend_pool_id = module.networking.app_lb_backend_pool_id
  app_lb_ip              = module.networking.app_lb_private_ip
  db_host                = module.database.primary_server_fqdn
  db_name                = module.database.database_name
  db_user                = var.db_admin_username
  db_password            = var.db_admin_password
  tags                   = var.tags
}