# Shared tools subscription (agents, Terraform state, pipeline identities)
provider "azurerm" {
  features {}
  tenant_id                       = var.tenant_id
  subscription_id                 = var.tools_subscription_id
  resource_provider_registrations = "none"
  storage_use_azuread             = true
}

# HUB subscription: virtual hub connection and Private DNS zone links
provider "azurerm" {
  alias = "hub"
  features {}
  tenant_id                       = var.tenant_id
  subscription_id                 = var.hub_subscription_id
  resource_provider_registrations = "none"
}

provider "azapi" {
  tenant_id       = var.tenant_id
  subscription_id = var.tools_subscription_id
}
