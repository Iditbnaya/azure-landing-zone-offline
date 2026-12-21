# Terraform state: Entra ID auth only, no shared keys, private endpoint,
# versioning, 30-day soft delete, CanNotDelete lock.
resource "azurerm_resource_group" "state" {
  name     = coalesce(var.resource_group_name, "rg-platform-tfstate-${var.location_short}-001")
  location = var.location
  tags     = var.tags
}

resource "azurerm_storage_account" "state" {
  name                     = var.state_storage_account_name
  resource_group_name      = azurerm_resource_group.state.name
  location                 = var.location
  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = var.state_storage_replication

  lifecycle {
    prevent_destroy = true
  }

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = length(var.bootstrap_allowed_public_ips) > 0

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
    ip_rules       = var.bootstrap_allowed_public_ips
  }

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 30
    }

    container_delete_retention_policy {
      days = 30
    }
  }

  tags = var.tags
}

# Created through the management plane (storage_account_id), so it works while
# public network access is disabled.
resource "azurerm_storage_container" "state" {
  for_each = toset(var.state_containers)

  name                  = each.key
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_private_endpoint" "state_blob" {
  name                = coalesce(var.blob_private_endpoint_name, "pe-${var.state_storage_account_name}-blob")
  location            = var.location
  resource_group_name = azurerm_resource_group.state.name
  subnet_id           = var.private_endpoints_subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.state_storage_account_name}-blob"
    private_connection_resource_id = azurerm_storage_account.state.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [var.blob_dns_zone_id]
  }
}

resource "azurerm_management_lock" "state" {
  name       = "lock-tfstate-cannotdelete"
  scope      = azurerm_storage_account.state.id
  lock_level = "CanNotDelete"
  notes      = "Terraform state for the landing zone. Remove only with platform owner approval."
}

resource "azurerm_role_assignment" "state_operators" {
  for_each = toset(var.state_operator_principal_ids)

  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = each.key
}
