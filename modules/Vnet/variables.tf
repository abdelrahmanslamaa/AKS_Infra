variable "vnet_name" {
  type = string
  default = "aks_vnet"
}

variable "location" {
  type = string
  default = "australiaeast"
}

variable "rg_name" {
  type = string
}

variable "address_space" {
  default = ["10.1.0.0/16"]
}

variable "address_prefix" {
  default = ["10.1.1.0/24"]
}

variable "aks_subnet_name" {
  type = string
  default = "aks_subnet"
}