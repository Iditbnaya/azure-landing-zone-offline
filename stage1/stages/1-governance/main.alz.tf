# Management group hierarchy + policy, from the ALZ library and ./lib overrides.
# Do NOT add depends_on to this module (ALZ provider limitation) - use *_dependencies.
module "alz" {
  # Vendored module; no registry access required.
  source = "../../vendor/modules/avm-ptn-alz"

  architecture_name  = "governance"
  parent_resource_id = var.parent_management_group_id
  location           = var.location

  policy_default_values        = local.policy_default_values
  policy_assignments_to_modify = local.policy_assignments_to_modify

  subscription_placement                  = var.subscription_placement
  subscription_placement_destroy_behavior = "intermediate_root"

  role_assignment_name_use_random_uuid = true
  enable_telemetry                     = false

  # Tenant-level hierarchy settings are managed separately.
}
