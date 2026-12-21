variable "resource_group_name" {
  type        = string
  default     = null
  description = "Optional name for the state resource group to create."
}

variable "blob_private_endpoint_name" {
  type        = string
  default     = null
  description = "Optional name for the state Blob private endpoint."
}

variable "location" {
  type        = string
  description = "State storage region."
}

variable "location_short" {
  type        = string
  description = "Region abbreviation for the storage resource group."
}

variable "tags" {
  type        = map(string)
  description = "Storage resource tags."
}

variable "state_storage_account_name" {
  type        = string
  description = "Globally unique storage account name."
}

variable "state_storage_replication" {
  type        = string
  description = "Storage redundancy: LRS or ZRS."
}

variable "state_containers" {
  type        = list(string)
  description = "Ordered container names, backend container first."
}

variable "bootstrap_allowed_public_ips" {
  type        = list(string)
  description = "Temporary public IP exceptions; empty disables public access."
}

variable "state_operator_principal_ids" {
  type        = list(string)
  description = "Principal IDs granted Blob Data Contributor."
}

variable "private_endpoints_subnet_id" {
  type        = string
  description = "Subnet ID for the Blob private endpoint."
}

variable "blob_dns_zone_id" {
  type        = string
  description = "Central Blob private DNS zone ID."
}