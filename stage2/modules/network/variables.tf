variable "resource_names" {
  description = "Optional tools network names; omitted values use the original naming convention."
  type = object({
    network_rg               = optional(string)
    tools_vnet               = optional(string)
    agents_subnet            = optional(string, "snet-agents")
    managed_pool_subnet      = optional(string, "snet-mdp")
    private_endpoints_subnet = optional(string, "snet-pe")
    agents_nsg               = optional(string)
    private_endpoints_nsg    = optional(string)
    hub_connection           = optional(string)
  })
  default  = {}
  nullable = false
}

variable "suffix" {
  type        = string
  description = "Platform resource naming suffix."
}

variable "location" {
  type        = string
  description = "Tools spoke region."
}

variable "tags" {
  type        = map(string)
  description = "Network resource tags."
}

variable "vnet_address_space" {
  type        = list(string)
  description = "IPv4 prefixes allocated to the tools spoke."
}

variable "subnets" {
  description = "IPv4 subnet prefixes; managed_pool is used only for MDP."
  type = object({
    agents            = string
    managed_pool      = string
    private_endpoints = string
  })
}

variable "agent_platform" {
  type        = string
  description = "Agent selection controlling delegated subnet creation."
}

variable "dns_servers" {
  type        = list(string)
  description = "Custom resolver addresses, or an empty list for Azure DNS."
}

variable "virtual_hub_id" {
  type        = string
  description = "Existing hub resource ID."
}

variable "internet_security_enabled" {
  type        = bool
  nullable    = false
  description = "Whether the spoke accepts the hub default route."
}

variable "private_dns_zone_ids" {
  type        = map(string)
  description = "Central private DNS zone IDs by logical name."
}

variable "link_vnet_to_private_dns_zones" {
  type        = bool
  description = "Create links between the spoke and central DNS zones."
}