mock_provider "azapi" {}
mock_provider "azurerm" {}

variables {
  parent_management_group_id = "11111111-1111-4111-8111-111111111111"
  management_subscription_id = "22222222-2222-4222-8222-222222222222"
  location                   = "westeurope"
}

run "builtin_policy_baseline" {
  command = plan

  assert {
    condition = alltrue(flatten([
      for file_name in fileset(path.module, "lib/policy_set_definitions/*.json") : [
        for member in jsondecode(file("${path.module}/${file_name}")).properties.policyDefinitions :
        can(regex("(?i)^/providers/microsoft.authorization/policydefinitions/[0-9a-f-]{36}$", member.policyDefinitionId))
      ]
    ]))
    error_message = "Local initiatives must reference only Azure built-in policy IDs."
  }

  assert {
    condition     = length(module.alz.policy_definition_resource_ids) == 0 && length(module.alz.policy_set_definition_resource_ids) == 35
    error_message = "The ALZ architecture must publish only the reviewed initiatives and no individual policy definitions."
  }

  assert {
    condition = (
      length(output.management_group_resource_ids) == 11 &&
      length(output.policy_assignment_resource_ids) == 91 &&
      contains(keys(output.policy_assignment_resource_ids), "mg-sandbox/Enforce-ALZ-Sandbox") &&
      contains(keys(output.policy_assignment_resource_ids), "mg-decommissioned/Enforce-ALZ-Decomm")
    )
    error_message = "Check the assignment inventory and the two resource-type restrictions."
  }
}
