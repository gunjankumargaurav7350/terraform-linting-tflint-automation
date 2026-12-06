output "resource_group_ids" {
  description = "Map of Resource Group IDs."
  value       = { for k, m in module.resource_groups : k => m.id }
}

output "vm_ids" {
  description = "Map of TFLint-validated Linux VM IDs."
  value       = { for k, m in module.linux_vms : k => m.vm_id }
}
