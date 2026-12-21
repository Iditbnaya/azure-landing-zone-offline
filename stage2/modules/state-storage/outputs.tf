output "state_storage_account_id" {
  description = "Storage account scope for approved pipeline roles."
  value       = azurerm_storage_account.state.id
}

output "state_backend" {
  description = "Backend resource names for separately approved migration."
  value = {
    resource_group_name  = azurerm_resource_group.state.name
    storage_account_name = azurerm_storage_account.state.name
    container_name       = var.state_containers[0]
  }
}