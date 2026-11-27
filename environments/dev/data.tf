data "azurerm_key_vault" "this" {
  count               = var.use_existing_key_vault ? 1 : 0
  name                = var.key_vault_details.key_vault_name
  resource_group_name = var.key_vault_details.resource_group_name
}

data "azurerm_key_vault_secret" "vm_username" {
  count        = var.use_existing_key_vault ? 1 : 0
  name         = var.key_vault_details.secrets.vm_username
  key_vault_id = data.azurerm_key_vault.this[0].id
}

data "azurerm_key_vault_secret" "db_username" {
  count        = var.use_existing_key_vault ? 1 : 0
  name         = "db-username"
  key_vault_id = data.azurerm_key_vault.this[0].id
}

data "azurerm_key_vault_secret" "db_password" {
  count        = var.use_existing_key_vault ? 1 : 0
  name         = "db-password"
  key_vault_id = data.azurerm_key_vault.this[0].id
}

data "azurerm_key_vault_secret" "vm_password" {
  count = var.use_existing_key_vault && anytrue([
    for vm in values(var.virtual_machines_config) :
    lower(vm.authentication_method) == "password"
  ]) ? 1 : 0
  name         = var.key_vault_details.secrets.vm_password
  key_vault_id = data.azurerm_key_vault.this[0].id
}

data "azurerm_key_vault_secret" "ssh_public_key" {
  count = var.use_existing_key_vault && anytrue([
    for vm in values(var.virtual_machines_config) :
    lower(vm.authentication_method) == "ssh_key"
  ]) ? 1 : 0
  name         = "linux-vm-ssh-public-key"
  key_vault_id = data.azurerm_key_vault.this[0].id
}

resource "random_password" "vm_password" {
  count            = var.use_existing_key_vault ? 0 : 1
  length           = 16
  special          = true
  override_special = "!@#%&*-_=+"
}

resource "random_password" "db_password" {
  count            = var.use_existing_key_vault ? 0 : 1
  length           = 16
  special          = true
  override_special = "!@#%&*-_=+"
}

resource "random_string" "suffix" {
  length  = 5
  special = false
  upper   = false
}

data "http" "my_ip" {
  url = "https://api.ipify.org"
}
