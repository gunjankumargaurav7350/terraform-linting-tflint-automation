variable "location" {
  type        = string
  description = "Primary Azure region for deploying resources."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Deployment environment label (dev, uat, prod)."
  default     = "prod"
}

variable "resource_groups" {
  type = map(object({
    location = optional(string)
  }))
  description = "Map of Azure Resource Groups."
  default = {
    "rg-tflint-compliant-prod" = {}
  }
}

variable "storage_accounts" {
  type = map(object({
    resource_group_key = string
    replication_type   = optional(string, "GRS")
  }))
  description = "Map of compliant Storage Accounts."
  default = {
    "sttflintcomp001" = {
      resource_group_key = "rg-tflint-compliant-prod"
    }
  }
}

variable "virtual_networks" {
  type = map(object({
    resource_group_key = string
    address_space      = list(string)
    subnets = map(object({
      address_prefixes = list(string)
    }))
  }))
  description = "Map of Virtual Networks."
  default = {
    "vnet-tflint-prod" = {
      resource_group_key = "rg-tflint-compliant-prod"
      address_space      = ["10.60.0.0/16"]
      subnets = {
        "snet-vm" = { address_prefixes = ["10.60.1.0/24"] }
      }
    }
  }
}

variable "virtual_machines" {
  type = map(object({
    resource_group_key = string
    vnet_key           = string
    subnet_name        = string
    size               = optional(string, "Standard_D2s_v5")
  }))
  description = "Map of TFLint-compliant Linux VMs."
  default = {
    "vm-tflint-01" = {
      resource_group_key = "rg-tflint-compliant-prod"
      vnet_key           = "vnet-tflint-prod"
      subnet_name        = "snet-vm"
    }
  }
}
