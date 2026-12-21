resource "azurerm_private_dns_zone_virtual_network_link" "tools" {
  provider = azurerm.hub
  for_each = local.zone_link_ids

  name                  = "link-vnet-tools-${var.suffix}"
  resource_group_name   = provider::azurerm::parse_resource_id(each.value).resource_group_name
  private_dns_zone_name = provider::azurerm::parse_resource_id(each.value).resource_name
  virtual_network_id    = azurerm_virtual_network.tools.id
  registration_enabled  = false
  tags                  = var.tags
}
