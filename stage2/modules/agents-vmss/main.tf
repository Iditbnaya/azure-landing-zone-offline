# Azure DevOps scale set agents (elastic pool). Azure DevOps manages the instance count,
# installs the agent extension and tags - those are ignored below. No public IP: egress
# requires approved routing. Register the pool in Azure DevOps after apply.
resource "azurerm_linux_virtual_machine_scale_set" "agents" {
  name                = coalesce(var.vmss_name, "vmss-ado-agents-${var.suffix}")
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.agent_vm_size
  instances           = 0
  admin_username      = "azdoadmin"

  overprovision               = false
  single_placement_group      = false
  upgrade_mode                = "Manual"
  platform_fault_domain_count = 1

  disable_password_authentication = true
  admin_ssh_key {
    username   = "azdoadmin"
    public_key = var.agent_admin_ssh_public_key
  }

  source_image_id = var.agent_image_id

  dynamic "source_image_reference" {
    for_each = var.agent_image_id == null ? [1] : []
    content {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts-gen2"
      version   = "latest"
    }
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  network_interface {
    name    = "nic-agents"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = var.subnet_id
    }
  }

  boot_diagnostics {}

  tags = var.tags

  lifecycle {
    ignore_changes = [
      instances,
      extension,
      tags["__AzureDevOpsElasticPool"],
      tags["__AzureDevOpsElasticPoolTimeStamp"],
    ]
    precondition {
      condition     = var.agent_admin_ssh_public_key != null
      error_message = "agent_admin_ssh_public_key is required when agent_platform = vmss."
    }
  }
}
