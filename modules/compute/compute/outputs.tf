output "web_vm_names" {
  description = "Names of web VMs"
  value = azurerm_linux_virtual_machine.web[*].name
}

output "app_vm_names" {
  description = "Names of app VMs"
  value = azurerm_linux_virtual_machine.app[*].name
}

output "bastion_host_name" {
  description = "Name of the bastion host"
  value = azurerm_bastion_host.main.name
}

output "web_vm_ids" {
  description = "IDs of web VMs"
  value = azurerm_linux_virtual_machine.web[*].id
}

output "app_vm_ids" {
  description = "IDs of app VMs"
  value = azurerm_linux_virtual_machine.app[*].id
}