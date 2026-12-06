locals {
  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  name     = each.key
  location = coalesce(each.value.location, var.location)
  tags     = local.common_tags
}

module "storage_accounts" {
  source   = "./modules/storage_account"
  for_each = var.storage_accounts

  name                = each.key
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  location            = module.resource_groups[each.value.resource_group_key].location
  replication_type    = each.value.replication_type
  tags                = local.common_tags
}

module "networks" {
  source   = "./modules/network"
  for_each = var.virtual_networks

  vnet_name           = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  address_space       = each.value.address_space
  subnets             = each.value.subnets
  tags                = local.common_tags
}

module "linux_vms" {
  source   = "./modules/linux_vm"
  for_each = var.virtual_machines

  vm_name             = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  subnet_id           = module.networks[each.value.vnet_key].subnet_ids[each.value.subnet_name]
  size                = each.value.size
  tags                = local.common_tags
}
