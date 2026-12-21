module "network" {
  source = "./modules/network"
  providers = {
    azurerm     = azurerm
    azurerm.hub = azurerm.hub
  }

  suffix                         = local.suffix
  resource_names                 = local.names
  location                       = var.location
  tags                           = var.tags
  agent_platform                 = var.agent_platform
  vnet_address_space             = var.vnet_address_space
  subnets                        = var.subnets
  dns_servers                    = var.dns_servers
  virtual_hub_id                 = var.virtual_hub_id
  internet_security_enabled      = var.internet_security_enabled
  private_dns_zone_ids           = var.private_dns_zone_ids
  link_vnet_to_private_dns_zones = var.link_vnet_to_private_dns_zones
}

module "state_storage" {
  source = "./modules/state-storage"

  resource_group_name          = local.names.state_rg
  blob_private_endpoint_name   = lookup(local.names, "blob_private_endpoint", null)
  location                     = var.location
  location_short               = var.location_short
  tags                         = var.tags
  state_storage_account_name   = var.state_storage_account_name
  state_storage_replication    = var.state_storage_replication
  state_containers             = var.state_containers
  state_operator_principal_ids = var.state_operator_principal_ids
  bootstrap_allowed_public_ips = var.bootstrap_allowed_public_ips
  private_endpoints_subnet_id  = module.network.private_endpoints_subnet_id
  blob_dns_zone_id             = var.private_dns_zone_ids["blob"]
}

module "pipeline_identities" {
  source = "./modules/pipeline-identities"

  resource_group_name      = local.names.identity_rg
  suffix                   = local.suffix
  location                 = var.location
  tags                     = var.tags
  azure_devops             = var.azure_devops
  pipeline_identities      = var.pipeline_identities
  state_storage_account_id = module.state_storage.state_storage_account_id
}

resource "azurerm_resource_group" "agents" {
  count = var.agent_platform == "none" ? 0 : 1

  name     = local.names.agents_rg
  location = var.location
  tags     = var.tags
}

module "agents_vmss" {
  source = "./modules/agents-vmss"
  count  = var.agent_platform == "vmss" ? 1 : 0

  vmss_name                  = lookup(local.names, "vmss", null)
  suffix                     = local.suffix
  location                   = var.location
  tags                       = var.tags
  resource_group_name        = azurerm_resource_group.agents[0].name
  subnet_id                  = module.network.agents_subnet_id
  agent_vm_size              = var.agent_vm_size
  agent_image_id             = var.agent_image_id
  agent_admin_ssh_public_key = var.agent_admin_ssh_public_key
}

module "agents_mdp" {
  source = "./modules/agents-mdp"
  count  = var.agent_platform == "mdp" ? 1 : 0

  suffix                             = local.suffix
  location                           = var.location
  tags                               = var.tags
  resource_group_id                  = azurerm_resource_group.agents[0].id
  tools_vnet_id                      = module.network.tools_vnet_id
  subnet_id                          = module.network.managed_pool_subnet_id
  agent_vm_size                      = var.agent_vm_size
  agent_image_id                     = var.agent_image_id
  agent_max_count                    = var.agent_max_count
  azure_devops                       = var.azure_devops
  devops_infrastructure_principal_id = var.devops_infrastructure_principal_id
}