variable "location" { type = string }
variable "resource_group_name" { type = string default = "cap01-shopnest-rg" }
variable "allowed_cidr" { type = string }
variable "admin_cidr" { type = string }
variable "owner" { type = string }
variable "expiry" { type = string }
variable "vm_size" { type = string default = "Standard_B2s" }
variable "container_image" { type = string }
variable "key_vault_name" { type = string }
