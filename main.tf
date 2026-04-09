resource "azurerm_resource_group" "rg_name" {
  location = var.location
  name     = var.resource_group_name
}

module "acr_module" {
  source = "./modules/ACR"

  acr_location = var.location
  rg_name      = var.resource_group_name
  depends_on   = [azurerm_resource_group.rg_name]
}


module "Vnet" {
  source = "./modules/Vnet"

  location = var.location
  rg_name  = var.resource_group_name
  depends_on = [azurerm_resource_group.rg_name]
}

module "KeyVault" {
  source                      = "./modules/KeyVault"
  keyvault_name               = var.keyvault_name
  location                    = var.location
  resource_group_name         = var.resource_group_name
  service_principal_name      = var.service_principal_name
  depends_on = [azurerm_resource_group.rg_name]
}

module "AKS" {
  source = "./modules/AKS"

  aks_location        = var.location
  resource_group_name = var.resource_group_name
  acr_id              = module.acr_module.acr_id
  subnet              = module.Vnet.aks_subnet_id
  depends_on          = [module.acr_module]
}

resource "azurerm_key_vault_secret" "ssh_private_key" {
  key_vault_id = module.KeyVault.keyvault_id
  name         = "ssh-privte-nodejs-aks-cluster"
  value        = module.AKS.ssh_key
  depends_on   = [module.KeyVault, module.AKS]
}

resource "local_file" "kubeconfig" {
  depends_on = [module.AKS]
  filename   = "./kubeconfig"
  content    = module.AKS.kube_config
}
