locals {
  ado_issuer = var.azure_devops == null ? null : "https://vstoken.dev.azure.com/${var.azure_devops.organization_id}"
  ado_subject = {
    for k, v in var.pipeline_identities :
    k => "sc://${var.azure_devops.organization_name}/${var.azure_devops.project_name}/${v.service_connection_name}"
  }

  identity_role_assignments = merge({}, [
    for id_key, id in var.pipeline_identities : {
      for ra_key, ra in id.role_assignments : "${id_key}/${ra_key}" => merge(ra, { identity = id_key })
    }
  ]...)

  state_readers = { for k, v in var.pipeline_identities : k => v if v.state_access }
}
