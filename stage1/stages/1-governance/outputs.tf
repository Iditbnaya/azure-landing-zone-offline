output "management_group_resource_ids" {
  value = module.alz.management_group_resource_ids
}

output "policy_assignment_resource_ids" {
  value = module.alz.policy_assignment_resource_ids
}

output "enforcement_phase" {
  value = var.policy_enforcement_phase
}
