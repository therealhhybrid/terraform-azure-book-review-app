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

variable "vnet_address_space" {
  description = "VNet address space"
  type        = list(string)
}

variable "web_subnet_prefixes" {
  description = "Web tier subnet prefixes"
  type        = list(string)
}

variable "app_subnet_prefixes" {
  description = "App tier subnet prefixes"
  type        = list(string)
}

variable "db_subnet_prefixes" {
  description = "Database tier subnet prefixes"
  type        = list(string)
}

variable "tags" {
  description = "Tags for resources"
  type        = map(string)
}