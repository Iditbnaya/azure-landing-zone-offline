output "agent_pool_resource_id" {
  description = "Linux scale set resource ID."
  value       = azurerm_linux_virtual_machine_scale_set.agents.id
}