variable "suffix" {
  description = "Unique suffix for naming"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "admin_username" {
  description = "Database admin username"
  type        = string
}

variable "admin_password" {
  description = "Database admin password"
  type        = string
  sensitive   = true
}

variable "db_subnet_id" {
  description = "Subnet ID for primary database"
  type        = string
}

variable "db_subnet_id_replica" {
  description = "Subnet ID for replica database"
  type        = string
}

variable "private_dns_zone_id" {
  description = "Private DNS Zone ID"
  type        = string
}

variable "enable_ha" {
  description = "Enable high availability"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags for resources"
  type        = map(string)
}