variable "resource_group_name" {
  type = string
  default = "nodejs-aks-project"
}

variable "location" {
  type = string
  default = "australiaeast"
}

variable "service_principal_name" {
  type = string
  default = "aksproject"
}

variable "keyvault_name" {
  type = string
  default = "akskv03741"
}