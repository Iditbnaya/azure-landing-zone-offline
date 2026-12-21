variable "vmss_name" {
  type        = string
  default     = null
  description = "Optional name for the Linux agent scale set."
}

variable "suffix" {
  type        = string
  description = "Platform resource naming suffix."
}

variable "location" {
  type        = string
  description = "Scale set region."
}

variable "tags" {
  type        = map(string)
  description = "Scale set tags."
}

variable "resource_group_name" {
  type        = string
  description = "Shared agents resource group name."
}

variable "subnet_id" {
  type        = string
  description = "VMSS agent subnet ID."
}

variable "agent_vm_size" {
  type        = string
  description = "Scale set VM SKU."
}

variable "agent_image_id" {
  type        = string
  description = "Gallery version ID, or null for marketplace Ubuntu."
}

variable "agent_admin_ssh_public_key" {
  type        = string
  description = "Administrator SSH public key."
}