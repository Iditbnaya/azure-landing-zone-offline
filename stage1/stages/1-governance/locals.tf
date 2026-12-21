locals {
  # Management group ids. They must match lib/architecture_definitions/governance.alz_architecture_definition.yaml
  mg = {
    root           = "mg-alz"
    platform       = "mg-platform"
    management     = "mg-platform-management"
    connectivity   = "mg-platform-connectivity"
    identity       = "mg-platform-identity"
    security       = "mg-platform-security"
    landingzones   = "mg-landingzones"
    corp           = "mg-corp"
    online         = "mg-online"
    sandbox        = "mg-sandbox"
    decommissioned = "mg-decommissioned"
  }

  policy_default_values = {
    resource_group_location = jsonencode({ value = var.location })
  }

  # Assignments that are created in DoNotEnforce while policy_enforcement_phase = "audit".
  # Keep these lists in sync with the assignments in lib/.
  audit_phase_do_not_enforce = {
    (local.mg.root) = [
      "Deploy-MDFC-Plans", # built-in initiative for paid Defender plans
      "Deploy-MDEndpoints",
      "Deploy-MDEndpointsAMA",
      "Deploy-MDFC-OssDb",
    ]
    (local.mg.landingzones) = [
      "Deny-Subnet-Without-Nsg", # blocks azurerm_subnet + separate NSG association; spoke module must create subnets with NSG inline
      "Deny-IP-forwarding",      # confirm AKS network plugin (CNI Overlay) before enforcing
      "Enforce-ASR",
      "Deploy-VM-Backup",
      "Req-RG-Tags", # Deny - tag existing RGs first
    ]
    (local.mg.corp) = [
      "Deny-Public-Endpoints", # PaaS public access deny - enforce after workloads are private
    ]
  }

  phase_modifications = {
    for mg_id, names in local.audit_phase_do_not_enforce : mg_id => {
      policy_assignments = { for n in names : n => { enforcement_mode = "DoNotEnforce", parameters = null } }
    } if var.policy_enforcement_phase == "audit"
  }

  # The assignment merge is shallow, so carry the phase mode into the parameter override.
  parameter_modifications = {
    (local.mg.landingzones) = {
      policy_assignments = {
        "Req-RG-Tags" = {
          enforcement_mode = try(local.phase_modifications[local.mg.landingzones].policy_assignments["Req-RG-Tags"].enforcement_mode, "Default")
          parameters = {
            projectTag     = jsonencode({ value = var.required_rg_tags[0] })
            environmentTag = jsonencode({ value = var.required_rg_tags[1] })
          }
        }
      }
    }
  }

  policy_assignments_to_modify = {
    for mg_id in setunion(keys(local.phase_modifications), keys(local.parameter_modifications), keys(var.policy_assignments_to_modify)) : mg_id => {
      policy_assignments = merge(
        try(local.phase_modifications[mg_id].policy_assignments, {}),
        try(var.policy_assignments_to_modify[mg_id].policy_assignments, {}),
        # Keep required parameters when a user overrides only enforcement or roles.
        { for name, base in try(local.parameter_modifications[mg_id].policy_assignments, {}) : name => merge(
          base,
          try(var.policy_assignments_to_modify[mg_id].policy_assignments[name], {}),
          { parameters = merge(base.parameters, try(var.policy_assignments_to_modify[mg_id].policy_assignments[name].parameters, {})) }
        ) }
      )
    }
  }
}
