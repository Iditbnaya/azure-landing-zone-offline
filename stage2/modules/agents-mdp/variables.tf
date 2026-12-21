variable "suffix" {
  type        = string
  description = "Platform resource naming suffix."
}

variable "location" {
  type        = string
  description = "Managed pool and Dev Center region."
}

variable "tags" {
  type        = map(string)
  description = "Managed pool and Dev Center tags."
}

variable "resource_group_id" {
  type        = string
  description = "Shared agents resource group ID."
}

variable "tools_vnet_id" {
  type        = string
  description = "VNet scope for DevOpsInfrastructure roles."
}

variable "subnet_id" {
  type        = string
  description = "Delegated managed pool subnet ID."
}

variable "agent_vm_size" {
  type        = string
  description = "Managed pool VM SKU."
}

variable "agent_image_id" {
  type        = string
  description = "Gallery version ID, or null for the standard Ubuntu image."
}

variable "agent_max_count" {
  type        = number
  description = "Pool concurrency and organization parallelism."
}

variable "devops_infrastructure_principal_id" {
  type        = string
  description = "DevOpsInfrastructure service principal object ID."
}

variable "azure_devops" {
  description = "Organization and project authorized to use the pool."
  type = object({
    organization_name = string
    project_name      = string
  })
}