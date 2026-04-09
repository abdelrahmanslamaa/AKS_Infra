terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.32.0"
    }
  }
}
data "azurerm_kubernetes_service_versions" "aks_version" {
  location        = var.aks_location
  include_preview = false
}

resource "azurerm_log_analytics_workspace" "logs" {
  name                = "aks-logs-workspace"
  location            = var.aks_location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "azurerm_kubernetes_cluster" "aks_cluster" {
  location                          = var.aks_location
  name                              = "nodejs_aks_cluster"
  resource_group_name               = var.resource_group_name
  dns_prefix                        = "${var.resource_group_name}-cluster"
  kubernetes_version                = data.azurerm_kubernetes_service_versions.aks_version.latest_version
  node_resource_group               = "${var.resource_group_name}-node_group"
  sku_tier                          = "Free"
  role_based_access_control_enabled = true
   oidc_issuer_enabled = true 
  default_node_pool {
    name                 = "systempool"
    vm_size              = "Standard_D2s_v3"
    auto_scaling_enabled = true
    min_count            = 1
    max_count            = 2
    vnet_subnet_id       = var.subnet
  }
  identity {
    type = "SystemAssigned"
  }

  linux_profile {
    admin_username = "ubuntu"
    ssh_key {
      key_data = tls_private_key.ssh_key.public_key_openssh
    }
  }
  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
  }
  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.logs.id
  }
}

resource "azurerm_kubernetes_cluster_node_pool" "app_pool" {
  name                  = "apppool"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks_cluster.id
  vm_size               = "Standard_D2s_v3"
  vnet_subnet_id        = var.subnet
  node_count            = 1

  mode = "User"

  node_labels = {
    workload = "applications"
  }
}

resource "azurerm_role_assignment" "acr_aks_assignment" {
  principal_id         = azurerm_kubernetes_cluster.aks_cluster.kubelet_identity[0].object_id
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  depends_on           = [azurerm_kubernetes_cluster.aks_cluster]
}
