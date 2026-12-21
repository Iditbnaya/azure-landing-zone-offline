locals {
  suffix        = var.suffix
  zone_link_ids = var.link_vnet_to_private_dns_zones ? var.private_dns_zone_ids : {}

  network_cidrs = {
    vnet = coalesce(var.vnet_address_space, [])
    subnets = concat(
      [var.subnets.agents, var.subnets.private_endpoints],
      var.agent_platform == "mdp" ? [var.subnets.managed_pool] : []
    )
  }

  # cidrnetmask rejects IPv6; reconstructing the prefix rejects host bits.
  network_cidrs_valid = length(local.network_cidrs.vnet) > 0 && alltrue([
    for cidr in flatten(values(local.network_cidrs)) : try(
      can(cidrnetmask(cidr)) && cidr == format("%s/%d", cidrhost(cidr, 0), tonumber(split("/", cidr)[1])),
      false
    )
  ])

  # Inclusive integer bounds, kept in lists so duplicate prefixes are detectable.
  network_ranges = {
    for group, cidrs in local.network_cidrs : group => [
      for cidr in cidrs : {
        for bound, host in { first = 0, last = -1 } : bound => sum([
          for i, octet in split(".", cidrhost(cidr, host)) : tonumber(octet) * pow(256, 3 - i)
        ])
      } if local.network_cidrs_valid
    ]
  }
}

resource "azurerm_resource_group" "network" {
  name     = coalesce(var.resource_names.network_rg, "rg-network-${local.suffix}")
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "tools" {
  name                = coalesce(var.resource_names.tools_vnet, "vnet-tools-${local.suffix}")
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = var.vnet_address_space
  dns_servers         = var.dns_servers
  tags                = var.tags

  lifecycle {
    precondition {
      condition     = local.network_cidrs_valid
      error_message = "Provide at least one VNet prefix and valid, network-aligned IPv4 CIDRs for all VNet prefixes and active subnets."
    }

    precondition {
      condition = alltrue([
        for subnet in local.network_ranges.subnets : anytrue([
          for vnet in local.network_ranges.vnet : vnet.first <= subnet.first && subnet.last <= vnet.last
        ])
      ])
      error_message = "Each active subnet must fit entirely within one VNet prefix."
    }

    precondition {
      condition = alltrue(flatten([
        for ranges in local.network_ranges : [
          for i, a in ranges : [
            for j, b in ranges : a.last < b.first || b.last < a.first if i < j
          ]
        ]
      ]))
      error_message = "VNet prefixes must not overlap each other, and active subnets must not overlap each other."
    }
  }
}

resource "azurerm_network_security_group" "agents" {
  name                = coalesce(var.resource_names.agents_nsg, "nsg-agents-${local.suffix}")
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = var.tags
  # Default rules only. The hub controls egress when routing intent is configured.
}

resource "azurerm_network_security_group" "private_endpoints" {
  name                = coalesce(var.resource_names.private_endpoints_nsg, "nsg-pe-${local.suffix}")
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = var.tags
}

resource "azurerm_subnet" "agents" {
  name                 = var.resource_names.agents_subnet
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.tools.name
  address_prefixes     = [var.subnets.agents]

  default_outbound_access_enabled = false
}

resource "azurerm_subnet" "managed_pool" {
  count = var.agent_platform == "mdp" ? 1 : 0

  name                 = var.resource_names.managed_pool_subnet
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.tools.name
  address_prefixes     = [var.subnets.managed_pool]

  default_outbound_access_enabled = false

  delegation {
    name = "mdp"
    service_delegation {
      name    = "Microsoft.DevOpsInfrastructure/pools"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet" "private_endpoints" {
  name                 = var.resource_names.private_endpoints_subnet
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.tools.name
  address_prefixes     = [var.subnets.private_endpoints]

  default_outbound_access_enabled   = false
  private_endpoint_network_policies = "Enabled"
}

resource "azurerm_subnet_network_security_group_association" "agents" {
  subnet_id                 = azurerm_subnet.agents.id
  network_security_group_id = azurerm_network_security_group.agents.id
}

resource "azurerm_subnet_network_security_group_association" "managed_pool" {
  count = var.agent_platform == "mdp" ? 1 : 0

  subnet_id                 = azurerm_subnet.managed_pool[0].id
  network_security_group_id = azurerm_network_security_group.agents.id
}

resource "azurerm_subnet_network_security_group_association" "private_endpoints" {
  subnet_id                 = azurerm_subnet.private_endpoints.id
  network_security_group_id = azurerm_network_security_group.private_endpoints.id
}

# Connect the spoke to the virtual hub without spoke route tables.
resource "azurerm_virtual_hub_connection" "tools" {
  provider = azurerm.hub

  name                      = coalesce(var.resource_names.hub_connection, "conn-vnet-tools-${local.suffix}")
  virtual_hub_id            = var.virtual_hub_id
  remote_virtual_network_id = azurerm_virtual_network.tools.id
  internet_security_enabled = var.internet_security_enabled
}
