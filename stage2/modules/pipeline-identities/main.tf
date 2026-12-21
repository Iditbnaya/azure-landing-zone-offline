# One user-assigned identity per Azure DevOps service connection, federated with
# Azure DevOps (Workload Identity Federation - no secrets).
resource "azurerm_resource_group" "identity" {
  name     = coalesce(var.resource_group_name, "rg-identity-${var.suffix}")
  location = var.location
  tags     = var.tags
}

resource "azurerm_user_assigned_identity" "pipeline" {
  for_each = var.pipeline_identities

  name                = coalesce(each.value.identity_name, "id-${each.value.service_connection_name}")
  location            = var.location
  resource_group_name = azurerm_resource_group.identity.name
  tags                = var.tags
}

resource "azurerm_federated_identity_credential" "pipeline" {
  for_each = var.pipeline_identities

  name                      = "ado-${each.value.service_connection_name}"
  user_assigned_identity_id = azurerm_user_assigned_identity.pipeline[each.key].id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = local.ado_issuer
  subject                   = local.ado_subject[each.key]
}

resource "azurerm_role_assignment" "pipeline" {
  for_each = local.identity_role_assignments

  scope                = each.value.scope
  role_definition_name = each.value.role_definition_name
  principal_id         = azurerm_user_assigned_identity.pipeline[each.value.identity].principal_id
  principal_type       = "ServicePrincipal"
}

# State access: data-plane role on the state account (plan needs it for the blob lease lock).
resource "azurerm_role_assignment" "pipeline_state" {
  for_each = local.state_readers

  scope                = var.state_storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.pipeline[each.key].principal_id
  principal_type       = "ServicePrincipal"
}
