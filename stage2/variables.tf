# ---------------------------------------------------------------- general
variable "tenant_id" {
  type        = string
  description = "Directory ID shared by both subscriptions."
  validation {
    condition = alltrue([for id in concat([var.tenant_id, var.tools_subscription_id, var.hub_subscription_id], var.state_operator_principal_ids) :
      can(regex("(?i)^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$", id)) && try(trim(id, "0-") != "", false)
    ])
    error_message = "Enter valid directory, subscription and operator object IDs."
  }
}

variable "tools_subscription_id" {
  type        = string
  description = "Subscription for shared tools and state."
}

variable "hub_subscription_id" {
  type        = string
  description = "Subscription that holds the vWAN hub and the central Private DNS zones."
}

variable "location" {
  type        = string
  description = "Azure region code."
  validation {
    condition     = can(regex("^[a-z][a-z0-9]+$", var.location)) && can(regex("^[a-z0-9]+$", var.location_short))
    error_message = "Enter a lowercase Azure region code and short naming code."
  }
}

variable "location_short" {
  type        = string
  description = "Short region code used in resource names."
}

variable "tags" {
  type        = map(string)
  description = "Approved resource tags."
  validation {
    condition     = alltrue([for k in ["Project", "env"] : can(regex("^[^<>]+$", trimspace(var.tags[k])))])
    error_message = "Set Project and env tags."
  }
}

variable "resource_names" {
  type        = map(string)
  default     = {}
  description = "Optional Stage 2 name overrides. Omit keys to retain the generated names. Changing existing names may replace resources."

  validation {
    condition     = try(alltrue([for key in keys(var.resource_names) : contains(keys(local.name_patterns), key)]), false)
    error_message = "Supply a non-null resource_names map using only: ${join(", ", keys(local.name_patterns))}."
  }
  validation {
    condition = alltrue([for key, name in coalesce(var.resource_names, {}) :
      can(regex(local.name_patterns[key], name)) if contains(keys(local.name_patterns), key)
    ])
    error_message = "Each resource_names override must be non-null, nonblank and valid for its resource type."
  }
  validation {
    condition = alltrue([for group in local.active_name_groups :
      length(distinct([for key in group : try(lower(var.resource_names[key]), lower(local.default_names[key]))])) == length(group)
    ])
    error_message = "Active resource groups, subnets and NSGs must each have unique names ignoring case, including defaults."
  }
}

# ---------------------------------------------------------------- network
variable "vnet_address_space" {
  type        = list(string)
  description = "Address space allocated by the network team for the tools spoke (TBD)."
}

variable "subnets" {
  description = "IPv4 prefixes for agents, private endpoints and the optional delegated MDP subnet."
  type = object({
    agents            = string # VM scale set agents
    managed_pool      = string # Managed DevOps Pools (delegated); can be empty when agent_platform != "mdp"
    private_endpoints = string
  })
}

variable "dns_servers" {
  type        = list(string)
  default     = []
  description = "Custom DNS servers for the spoke (for example the DNS Private Resolver inbound IP or the hub DNS). Empty = Azure-provided DNS."
}

variable "virtual_hub_id" {
  type        = string
  description = "Full resource ID of the existing Virtual Hub."
  validation {
    condition     = can(regex("(?i)^/subscriptions/${var.hub_subscription_id}/resourceGroups/[^/<>]+/providers/Microsoft[.]Network/virtualHubs/[^/<>]+$", var.virtual_hub_id))
    error_message = "Use a Virtual Hub ID in the hub subscription."
  }
}

variable "internet_security_enabled" {
  type        = bool
  nullable    = false
  description = "Accept the hub default route only when approved by the network owner."
}

variable "private_dns_zone_ids" {
  type        = map(string)
  description = "Central Private DNS zones. 'blob' is required for the state account private endpoint."
  validation {
    condition = try(endswith(lower(var.private_dns_zone_ids["blob"]), "/privatelink.blob.core.windows.net"), false) && alltrue([
      for id in values(var.private_dns_zone_ids) : can(regex("(?i)^/subscriptions/${var.hub_subscription_id}/resourceGroups/[^/<>]+/providers/Microsoft[.]Network/privateDnsZones/[^/<>]+$", id))
    ])
    error_message = "Supply existing private DNS zone IDs in the hub subscription, including the Blob zone."
  }
}

variable "link_vnet_to_private_dns_zones" {
  type        = bool
  default     = true
  description = "Create VNet links from the tools spoke to the central zones. Set false when the spoke resolves through custom DNS servers that already forward to the zones."
}

# ---------------------------------------------------------------- Terraform state
variable "state_storage_account_name" {
  type        = string
  description = "Globally unique state account name."
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.state_storage_account_name))
    error_message = "Enter 3 to 24 lowercase letters or digits for the storage account."
  }
}

variable "state_storage_replication" {
  type        = string
  default     = "ZRS"
  description = "State storage redundancy: ZRS or LRS."
  validation {
    condition     = try(contains(["LRS", "ZRS"], var.state_storage_replication), false)
    error_message = "state_storage_replication must be LRS or ZRS."
  }
}

variable "state_containers" {
  type        = list(string)
  default     = ["tfstate"]
  description = "Unique state container names; the first is returned in state_backend."
  validation {
    condition = try(
      length(var.state_containers) > 0 &&
      length(distinct(var.state_containers)) == length(var.state_containers) &&
      alltrue([for name in var.state_containers : trimspace(name) != ""]), false
    )
    error_message = "Provide at least one state container with unique, nonblank names."
  }
}

variable "bootstrap_allowed_public_ips" {
  type        = list(string)
  default     = []
  description = "ONLY for the first local run when the operator cannot reach the private endpoint: public IPs allowed on the state account. Set back to [] and apply from the pipeline to disable public access."
}

variable "state_operator_principal_ids" {
  type        = list(string)
  default     = []
  description = "Object ids of the people (or groups) who run the first local apply and migrate state. They get Storage Blob Data Contributor on the state account."
}

# ---------------------------------------------------------------- pipeline identities
variable "azure_devops" {
  type = object({
    organization_name = string
    organization_id   = string # GUID - Organization settings > Microsoft Entra; used in the federation issuer
    project_name      = string
  })
  description = "Organization and project for federation or managed pools."
  default     = null
  validation {
    condition = (length(var.pipeline_identities) == 0 && var.agent_platform != "mdp") || try(
      can(regex("(?i)^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$", var.azure_devops.organization_id)) &&
      alltrue([for value in [var.azure_devops.organization_name, var.azure_devops.project_name] : can(regex("^[^<>/]+$", trimspace(value)))]), false
    )
    error_message = "Set Azure DevOps organization name, organization GUID and project for identities or managed pools."
  }
}

variable "pipeline_identities" {
  type = map(object({
    service_connection_name = string
    identity_name           = optional(string)
    role_assignments = map(object({
      scope                = string
      role_definition_name = string
    }))
    state_access = optional(bool, false)
  }))
  description = "Federated pipeline identities by short name. State access requires explicit opt-in."
  validation {
    condition = alltrue([for identity in var.pipeline_identities :
      can(regex("^[A-Za-z0-9][A-Za-z0-9_-]{2,127}$", identity.identity_name != null ? identity.identity_name : "id-${identity.service_connection_name}"))
    ])
    error_message = "Identity names must be 3-128 characters, start with a letter or digit and contain only letters, digits, underscores or hyphens."
  }
  validation {
    condition = length(distinct([for identity in var.pipeline_identities :
      try(lower(coalesce(identity.identity_name, "id-${identity.service_connection_name}")), null)
    ])) == length(var.pipeline_identities)
    error_message = "Identity names must be unique ignoring case, including generated names."
  }
  validation {
    condition     = length(distinct([for identity in values(var.pipeline_identities) : try(lower(identity.service_connection_name), null)])) == length(var.pipeline_identities)
    error_message = "Service connection names must be unique ignoring case."
  }
  validation {
    condition = alltrue([for identity in values(var.pipeline_identities) :
      can(regex("^[a-zA-Z0-9_-]+$", identity.service_connection_name)) && alltrue([for role in values(identity.role_assignments) :
        can(regex("^/[^<>]+$", role.scope)) && can(regex("^[^<>]+$", trimspace(role.role_definition_name)))
      ])
    ])
    error_message = "Check service connection names and approved role scopes and names."
  }
}

# ---------------------------------------------------------------- agents
variable "agent_platform" {
  type        = string
  default     = "none"
  description = "Agent compute: vmss for a scale set, mdp for a managed pool, or none to omit compute."
  validation {
    condition     = contains(["vmss", "mdp", "none"], var.agent_platform)
    error_message = "agent_platform must be vmss, mdp or none."
  }
}

variable "agent_vm_size" {
  type        = string
  default     = "Standard_D2s_v5"
  description = "VM SKU for scale set or managed pool agents."
}

variable "agent_max_count" {
  type        = number
  default     = 2
  description = "Maximum concurrent agents for Managed DevOps Pools."
  validation {
    condition     = var.agent_platform != "mdp" || try(var.agent_max_count > 0 && floor(var.agent_max_count) == var.agent_max_count, false)
    error_message = "agent_max_count must be a positive integer for mdp."
  }
}

variable "agent_image_id" {
  type        = string
  default     = null
  description = "Approved Compute Gallery image version ID. Null selects a marketplace image."
  validation {
    condition     = var.agent_image_id == null || can(regex("(?i)^/subscriptions/[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}/resourceGroups/[^/<>[:space:]]+/providers/Microsoft[.]Compute/galleries/[a-z0-9_.]+/images/[a-z0-9_.-]+/versions/[0-9]+[.][0-9]+[.][0-9]+$", var.agent_image_id))
    error_message = "Supply a full Compute Gallery image version resource ID ending in /versions/major.minor.patch, or null."
  }
}

variable "agent_admin_ssh_public_key" {
  type        = string
  default     = null
  description = "Required for vmss: SSH public key for the scale set admin user (no password login)."
}

variable "devops_infrastructure_principal_id" {
  type    = string
  default = null
  validation {
    condition     = var.agent_platform != "mdp" || can(regex("(?i)^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$", var.devops_infrastructure_principal_id))
    error_message = "Enter the DevOpsInfrastructure service principal object ID for mdp."
  }
  description = "Required for mdp: object id of the 'DevOpsInfrastructure' service principal in the tenant (az ad sp list --display-name DevOpsInfrastructure)."
}
