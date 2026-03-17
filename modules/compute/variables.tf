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
  description = "Admin username for VMs"
  type        = string
}

variable "admin_password" {
  description = "Admin password for VMs"
  type        = string
  sensitive   = true
}

variable "web_subnet_ids" {
  description = "Web tier subnet IDs"
  type        = list(string)
}

variable "app_subnet_ids" {
  description = "App tier subnet IDs"
  type        = list(string)
}

variable "bastion_subnet_id" {
  description = "Bastion subnet ID"
  type        = string
}

variable "web_lb_backend_pool_id" {
  description = "Web load balancer backend pool ID"
  type        = string
}

variable "app_lb_backend_pool_id" {
  description = "App load balancer backend pool ID"
  type        = string
}

variable "app_lb_ip" {
  description = "App load balancer IP address"
  type        = string
}

variable "db_host" {
  description = "Database host"
  type        = string
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_user" {
  description = "Database user"
  type        = string
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "web_vm_count" {
  description = "Number of web VMs"
  type        = number
  default     = 2
}

variable "app_vm_count" {
  description = "Number of app VMs"
  type        = number
  default     = 2
}

variable "web_vm_size" {
  description = "Web VM size"
  type        = string
  default     = "Standard_B2s"
}

variable "app_vm_size" {
  description = "App VM size"
  type        = string
  default     = "Standard_B2s"
}

variable "tags" {
  description = "Tags for resources"
  type        = map(string)
}