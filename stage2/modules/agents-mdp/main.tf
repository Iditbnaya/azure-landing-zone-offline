# Managed DevOps Pools (alternative to scale set agents).
# Check regional availability of Microsoft.DevOpsInfrastructure for the chosen location first.
resource "azapi_resource" "dev_center" {
  type      = "Microsoft.DevCenter/devcenters@2024-02-01"
  name      = "dc-${var.suffix}"
  parent_id = var.resource_group_id
  location  = var.location
  body      = { properties = {} }
  tags      = var.tags
}

resource "azapi_resource" "dev_center_project" {
  type      = "Microsoft.DevCenter/projects@2024-02-01"
  name      = "dcp-${var.suffix}"
  parent_id = var.resource_group_id
  location  = var.location
  body = {
    properties = {
      devCenterId = azapi_resource.dev_center.id
    }
  }
  tags = var.tags
}

# The DevOpsInfrastructure service principal must be able to join the delegated subnet.
resource "azurerm_role_assignment" "mdp_vnet_reader" {
  scope                = var.tools_vnet_id
  role_definition_name = "Reader"
  principal_id         = var.devops_infrastructure_principal_id
}

resource "azurerm_role_assignment" "mdp_vnet_network_contributor" {
  scope                = var.tools_vnet_id
  role_definition_name = "Network Contributor"
  principal_id         = var.devops_infrastructure_principal_id
}

resource "azapi_resource" "managed_pool" {
  type      = "Microsoft.DevOpsInfrastructure/pools@2024-10-19"
  name      = "mdp-ado-${var.suffix}"
  parent_id = var.resource_group_id
  location  = var.location

  body = {
    properties = {
      devCenterProjectResourceId = azapi_resource.dev_center_project.id
      maximumConcurrency         = var.agent_max_count
      organizationProfile = {
        kind = "AzureDevOps"
        organizations = [{
          url         = "https://dev.azure.com/${var.azure_devops.organization_name}"
          projects    = [var.azure_devops.project_name]
          parallelism = var.agent_max_count
        }]
        permissionProfile = { kind = "CreatorOnly" }
      }
      agentProfile = { kind = "Stateless" }
      fabricProfile = {
        kind = "Vmss"
        sku  = { name = var.agent_vm_size }
        # jsondecode keeps the two shapes in one expression (a plain conditional would be a type error)
        images = [jsondecode(var.agent_image_id == null ? jsonencode({ wellKnownImageName = "ubuntu-22.04/latest" }) : jsonencode({ resourceId = var.agent_image_id }))]
        networkProfile = {
          subnetId = var.subnet_id
        }
      }
    }
  }

  tags = var.tags

  depends_on = [
    azurerm_role_assignment.mdp_vnet_reader,
    azurerm_role_assignment.mdp_vnet_network_contributor,
  ]

  lifecycle {
    precondition {
      condition     = var.devops_infrastructure_principal_id != null
      error_message = "devops_infrastructure_principal_id is required when agent_platform = mdp."
    }
  }
}
