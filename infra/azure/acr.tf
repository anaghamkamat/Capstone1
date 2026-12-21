# Existing Docker image can remain in Docker Hub or another registry.
# This creates ACR for the capstone's registry-promotion requirement.
resource "azurerm_container_registry" "app" {
  name                = "cap01shopnest${substr(md5(var.owner), 0, 8)}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false
}
