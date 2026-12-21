variable "resource_group_name" {
  type        = string
  default     = null
  description = "Optional name for the pipeline identity resource group to create."
}

variable "suffix" {
  type        = string
  description = "Platform resource naming suffix."
}

variable "location" {
  type        = string
  description = "Pipeline identity region."
}

variable "tags" {
  type        = map(string)
  description = "Identity resource tags."
}

variable "state_storage_account_id" {
  type        = string
  description = "Scope for identities explicitly granted state access."
}

variable "azure_devops" {
  description = "Federation organization and project, or null without identities."
  type = object({
    organization_name = string
    organization_id   = string
    project_name      = string
  })
}

variable "pipeline_identities" {
  description = "Service connections, approved roles and opt-in state grants by identity key."
  type = map(object({
    service_connection_name = string
    identity_name           = optional(string)
    role_assignments = map(object({
      scope                = string
      role_definition_name = string
    }))
    state_access = optional(bool, false)
  }))
}