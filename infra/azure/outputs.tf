output "vm_public_ip" { value = azurerm_public_ip.vm.ip_address }
output "vm_name" { value = azurerm_linux_virtual_machine.app.name }
output "resource_group_name" { value = azurerm_resource_group.main.name }
output "acr_login_server" { value = azurerm_container_registry.app.login_server }
output "key_vault_name" { value = azurerm_key_vault.main.name }
