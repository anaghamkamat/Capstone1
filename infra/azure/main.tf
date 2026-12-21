resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags = {
    Project = "RetailCustomerPortal"
    Owner = var.owner
    Capstone = "CAP01"
    Env = "Lab"
    Expiry = var.expiry
  }
}
