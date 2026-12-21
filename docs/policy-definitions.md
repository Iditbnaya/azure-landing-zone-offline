# Stage 1 | Built-in policy coverage

This is a tailored [Azure landing zone baseline](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/tailoring-alz), not full parity with the ALZ library. Stage 1 creates **no individual policy definitions**. It references Microsoft built-ins directly or through initiatives. There are 19 direct built-in policy assignments, 7 built-in initiative assignments and 65 assignments to 35 custom initiatives containing only built-in policies. See the [scope and enforcement inventory](policy-assignments.md).

The local `root_governance` archetype explicitly selects 34 initiatives at `mg-alz` instead of inheriting the vendor catalog. `Require-RG-Tags` at `mg-landingzones` references one built-in twice. The local library overrides nine mixed initiatives, preserving built-in member IDs, settings and reference IDs. The vendor files are source material, not a list of deployed definitions.

## Coverage decisions before deployment

Do not apply directly to existing state. Removing members, parameters, assignments, grants or definitions can fail or weaken existing protections. Inventory external dependencies and exceptions, stage replacement assignments, and follow [Microsoft migration guidance](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/design-area/migrate-azure-landing-zone-policies).

- Identity and Landing Zones no longer deny internet management ports or require subnet NSGs through the former direct policies. Built-in VM and subnet audits cannot replace write-time denial. Review NSGs, routes and management access independently.
- Corp no longer audits the named Private Link DNS zones. Review DNS centrally. Check unused resources and Hybrid Benefit separately instead of the former root cost initiative.
- Sandbox retains the blocked resource types, not the cross-subscription peering restriction. Decommissioned retains the allowed resource types, not VM shutdown. Enforce peering governance and shutdown separately.
- Review the omitted controls below before approving the baseline. Keep the existing built-in SQL TLS requirement: it can deny requests even during the audit phase. No new preview or audit-only substitutions were added.

## Custom initiatives

Counts are member references, not unique policies. Omitted names are relative to the matching vendor initiative. Check service-specific requirements separately where coverage was removed.

| Initiative | Built-in members | Omitted custom policies |
|---|---:|---|
| `Audit-TrustedLaunch` | 2 | None |
| `Deny-PublicPaaSEndpoints` | 45 | `Deny-LogicApp-Public-Network` |
| `Deploy-AUM-CheckUpdates` | 4 | None |
| `Enforce-ACSB` | 5 | None |
| `Enforce-Backup` | 6 | None |
| `Enforce-EncryptTransit_20241211` | 17 | `Append-AppService-httpsonly`, `Append-AppService-latestTLS`, `Deny-AppServiceApiApp-http`, `Deny-AppServiceFunctionApp-http`, `Deny-AppServiceWebApp-http`, `Deploy-MySQL-sslEnforcement`, `Deny-MySql-http`, `Deploy-PostgreSQL-sslEnforcement`, `Deny-PostgreSql-http`, `Append-Redis-sslEnforcement`, `Append-Redis-disableNonSslPort`, `Deny-Redis-http`, `Deploy-SqlMi-minTLS`, `Deny-SqlMi-minTLS`, `Deploy-SQL-minTLS`, `Deny-Sql-minTLS`, `Deploy-Storage-sslEnforcement`, `Deploy-LogicApp-TLS`, `Deny-LogicApps-Without-Https`, `Deny-EH-minTLS` |
| `Enforce-Encryption-CMK_20250218` | 30 | `Deny-EH-Premium-CMK` |
| `Enforce-Guardrails-APIM` | 10 | `Deny-APIM-TLS` |
| `Enforce-Guardrails-AppServices` | 18 | `Deny-AppService-without-BYOC` |
| `Enforce-Guardrails-Automation_20260910` | 5 | None |
| `Enforce-Guardrails-BotService` | 4 | None |
| `Enforce-Guardrails-CognitiveServices` | 9 | None |
| `Enforce-Guardrails-Compute` | 3 | None |
| `Enforce-Guardrails-ContainerApps` | 2 | None |
| `Enforce-Guardrails-ContainerInstance` | 1 | None |
| `Enforce-Guardrails-ContainerRegistry` | 12 | None |
| `Enforce-Guardrails-CosmosDb` | 6 | None |
| `Enforce-Guardrails-DataExplorer` | 4 | None |
| `Enforce-Guardrails-DataFactory` | 5 | None |
| `Enforce-Guardrails-EventGrid` | 8 | None |
| `Enforce-Guardrails-EventHub` | 4 | None |
| `Enforce-Guardrails-KeyVault-Sup` | 2 | None |
| `Enforce-Guardrails-KeyVault_20260203` | 29 | None |
| `Enforce-Guardrails-Kubernetes` | 16 | `Audit-AKS-kubenet` |
| `Enforce-Guardrails-MachineLearning` | 14 | None |
| `Enforce-Guardrails-MySQL` | 2 | None |
| `Enforce-Guardrails-Network_20260714` | 9 | `Deny-Subnet-Without-Udr`, `Deny-Subnet-Without-Nsg`, `Deny-Service-Endpoints`, `Deny-MgmtPorts-From-Internet`, `Deny-AppGw-Without-Tls`, `Modify-UDR`, `Modify-NSG` |
| `Enforce-Guardrails-OpenAI` | 9 | `Deny-CognitiveServices-RestrictOutboundNetworkAccess`, `Deny-CognitiveServices-NetworkAcls` |
| `Enforce-Guardrails-PostgreSQL` | 2 | None |
| `Enforce-Guardrails-SQL` | 7 | None |
| `Enforce-Guardrails-ServiceBus` | 4 | None |
| `Enforce-Guardrails-Storage` | 12 | `Deny-Storage-CopyScope`, `Deny-Storage-ServicesEncryption`, `Deny-Storage-LocalUser`, `Deny-Storage-SFTP`, `Deny-Storage-NetworkAclsBypass`, `Deny-Storage-ResourceAccessRulesTenantId`, `Deny-Storage-ResourceAccessRulesResourceId`, `Deny-Storage-NetworkAclsVirtualNetworkRules`, `Deny-Storage-ContainerDeleteRetentionPolicy`, `Deny-Storage-CorsRules` |
| `Enforce-Guardrails-Synapse` | 9 | None |
| `Enforce-Guardrails-VirtualDesktop` | 2 | None |
| `Require-RG-Tags` | 2 | None |
