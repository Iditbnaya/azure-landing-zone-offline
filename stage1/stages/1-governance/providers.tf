# Load the vendored ALZ library first, then apply local overrides from ./lib.
provider "alz" {
  library_overwrite_enabled  = true
  library_fetch_dependencies = false # never download library dependencies (platform/alz has none)
  library_references = [
    {
      custom_url = "${path.root}/../../vendor/alz-library/platform/alz"
    },
    {
      custom_url = "${path.root}/lib"
    }
  ]
}

provider "azapi" {
  subscription_id = var.management_subscription_id
}

provider "azurerm" {
  features {}
  subscription_id                 = var.management_subscription_id
  resource_provider_registrations = "none" # Register providers separately.
  storage_use_azuread             = true
}
