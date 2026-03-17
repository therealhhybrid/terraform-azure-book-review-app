variable "location" {
  description = "Azure region"
  type        = string
  default     = "West US"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "vnet_address_space" {
  description = "VNet address space"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "web_subnet_prefixes" {
  description = "Web tier subnet prefixes"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "app_subnet_prefixes" {
  description = "App tier subnet prefixes"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "db_subnet_prefixes" {
  description = "Database tier subnet prefixes"
  type        = list(string)
  default     = ["10.0.5.0/24", "10.0.6.0/24"]
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "dolapo_admin"
}

variable "admin_password" {
  description = "Admin password for VMs"
  type        = string
  sensitive   = true
}

variable "db_admin_username" {
  description = "Database admin username"
  type        = string
  default     = "dolapo_dbadmin"
}

variable "db_admin_password" {
  description = "Database admin password"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags for resources"
  type        = map(string)
  default = {
    Environment = "production"
    Project     = "BookReviewApp"
    ManagedBy   = "Terraform"
    Owner       = "Dolapo"
  }
}