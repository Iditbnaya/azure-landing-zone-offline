# ---------------------------------------------------------------- scope
variable "parent_management_group_id" {
  type        = string
  description = "Parent management group ID for the intermediate root (mg-alz). Use the tenant ID for the Tenant Root Group."
}

variable "management_subscription_id" {
  type        = string
  description = "Management subscription used by the Stage 1 Azure providers."
}

variable "location" {
  type        = string
  description = "Default region for policy assignments and their managed identities."
}

# ---------------------------------------------------------------- policy inputs
variable "required_rg_tags" {
  type        = list(string)
  default     = ["Project", "env"]
  description = "Resource group tag names for Req-RG-Tags on mg-landingzones, in projectTag, environmentTag order."

  validation {
    condition = try(
      length(var.required_rg_tags) == 2 &&
      length(distinct(compact([for tag in var.required_rg_tags : lower(trimspace(tag))]))) == 2,
      false
    )
    error_message = "required_rg_tags must contain exactly two nonblank tag names, distinct ignoring case and surrounding whitespace."
  }
}

variable "policy_enforcement_phase" {
  type        = string
  default     = "audit"
  description = "audit = high-impact assignments are created with DoNotEnforce (see locals.tf). enforce = library defaults."
  validation {
    condition     = contains(["audit", "enforce"], var.policy_enforcement_phase)
    error_message = "policy_enforcement_phase must be audit or enforce."
  }
}

variable "policy_assignments_to_modify" {
  type        = any
  default     = {}
  description = "Extra per-assignment changes merged over phase defaults. Assignment targets are fixed by the built-in-only library."

  validation {
    condition = alltrue(flatten([
      for group in var.policy_assignments_to_modify : [
        for assignment in group.policy_assignments : try(assignment.policy_definition_id, null) == null
      ]
    ]))
    error_message = "Do not override policy_definition_id. Only the reviewed targets in the governance library are supported."
  }
}

# ---------------------------------------------------------------- placement
variable "subscription_placement" {
  type = map(object({
    subscription_id       = string
    management_group_name = string
  }))
  default     = {}
  description = "Subscriptions to move into the new hierarchy. Key is arbitrary."
}
