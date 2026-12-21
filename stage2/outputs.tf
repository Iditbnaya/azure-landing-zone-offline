output "state_backend" {
  description = "Storage settings for a separately approved backend migration."
  value       = module.state_storage.state_backend
}

output "service_connections" {
  description = "Create each Azure DevOps service connection as: Azure Resource Manager > Workload identity federation (manual) > Managed identity, with these values."
  value       = module.pipeline_identities.service_connections
}

output "agent_pool_resource_id" {
  description = "Selected scale set or managed pool resource ID, or null without agents."
  value       = one(concat(module.agents_vmss[*].agent_pool_resource_id, module.agents_mdp[*].agent_pool_resource_id))
}

output "tools_vnet_id" {
  description = "Tools spoke virtual network resource ID."
  value       = module.network.tools_vnet_id
}
