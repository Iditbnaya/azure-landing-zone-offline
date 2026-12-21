output "tools_vnet_id" {
  description = "Tools spoke VNet resource ID."
  value       = azurerm_virtual_network.tools.id
}

output "agents_subnet_id" {
  description = "Subnet ID for VMSS agents."
  value       = azurerm_subnet.agents.id
}

output "managed_pool_subnet_id" {
  description = "Delegated subnet ID, or null without MDP."
  value       = one(azurerm_subnet.managed_pool[*].id)
}

output "private_endpoints_subnet_id" {
  description = "Subnet ID for private endpoints."
  value       = azurerm_subnet.private_endpoints.id
}