locals {
  suffix = "platform-${var.location_short}-001"

  rg_pattern      = "^[\\p{L}\\p{Nd}_.()-]{0,89}[\\p{L}\\p{Nd}_()-]$"
  network_pattern = "^[A-Za-z0-9]([A-Za-z0-9_.-]{0,78}[A-Za-z0-9_])?$"
  name_patterns = {
    network_rg               = local.rg_pattern
    state_rg                 = local.rg_pattern
    identity_rg              = local.rg_pattern
    agents_rg                = local.rg_pattern
    tools_vnet               = "^[A-Za-z0-9][A-Za-z0-9_.-]{0,62}[A-Za-z0-9_]$"
    agents_subnet            = local.network_pattern
    managed_pool_subnet      = local.network_pattern
    private_endpoints_subnet = local.network_pattern
    agents_nsg               = local.network_pattern
    private_endpoints_nsg    = local.network_pattern
    hub_connection           = local.network_pattern
    blob_private_endpoint    = "^[A-Za-z0-9][A-Za-z0-9_.-]{0,62}[A-Za-z0-9_]$"
    # The Linux scale set name is also the default computer name prefix.
    vmss = "^[A-Za-z0-9]([A-Za-z0-9-]{0,56}[A-Za-z0-9])?$"
  }

  # Resolve defaults in collision domains before comparing or passing names on.
  default_names = {
    network_rg               = "rg-network-${local.suffix}"
    state_rg                 = "rg-platform-tfstate-${var.location_short}-001"
    identity_rg              = "rg-identity-${local.suffix}"
    agents_rg                = "rg-devops-agents-${local.suffix}"
    agents_subnet            = "snet-agents"
    managed_pool_subnet      = "snet-mdp"
    private_endpoints_subnet = "snet-pe"
    agents_nsg               = "nsg-agents-${local.suffix}"
    private_endpoints_nsg    = "nsg-pe-${local.suffix}"
  }
  names = merge(local.default_names, coalesce(var.resource_names, {}))

  active_name_groups = [
    concat(["network_rg", "state_rg", "identity_rg"], var.agent_platform == "none" ? [] : ["agents_rg"]),
    concat(["agents_subnet", "private_endpoints_subnet"], var.agent_platform == "mdp" ? ["managed_pool_subnet"] : []),
    ["agents_nsg", "private_endpoints_nsg"],
  ]
}
