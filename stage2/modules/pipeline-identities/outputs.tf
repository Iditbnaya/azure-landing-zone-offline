output "service_connections" {
  description = "Federation details keyed by service connection name."
  value = {
    for k, v in var.pipeline_identities : v.service_connection_name => {
      client_id = azurerm_user_assigned_identity.pipeline[k].client_id
      issuer    = local.ado_issuer
      subject   = local.ado_subject[k]
    }
  }
}