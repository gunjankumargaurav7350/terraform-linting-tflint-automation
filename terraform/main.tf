module "core_rg" {
  source = "./modules/resource_group"

  name     = var.resource_group_name
  location = var.location
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
