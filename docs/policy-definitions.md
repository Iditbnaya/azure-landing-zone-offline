# Stage 1 policy definitions and initiatives

Stage 1 creates **151 custom policy definitions and 45 custom initiatives** (policy set definitions). Azure supplies the built-in policies and initiatives referenced by the library. Stage 1 does not recreate those built-ins. A custom initiative can consist entirely of built-in policies.

## Where the objects are defined

| Management group | Custom policies | Custom initiatives | Available for assignment |
| --- | ---: | ---: | --- |
| `mg-alz` | 151 | 44 | Intermediate root and all descendants |
| `mg-landingzones` | 0 | 1 | Landing Zones and its descendants, including Corp and Online |
| Other nine management groups | 0 | 0 | Ancestor definitions remain available; no local copies |

The [governance architecture](../stage1/stages/1-governance/lib/architecture_definitions/governance.alz_architecture_definition.yaml) selects the archetypes. Stage 1 loads the [vendor library](../stage1/vendor/alz-library/platform/alz/) first, then the [local overrides](../stage1/stages/1-governance/lib/). The root retains the vendor definitions. The Landing Zones override adds `Require-RG-Tags`. Removing an assignment does not remove its definition. Deprecated entries remain in the inventory.

**Definition scope is not assignment scope.** Publishing a definition makes it available, not active. A direct assignment is created at its target scope. Descendants inherit applicable assignments from ancestors, subject to exclusions and exemptions; these are not additional direct assignments. A policy referenced by an assigned initiative need not have its own direct assignment. See [Policy assignments](policy-assignments.md) for targets and enforcement modes. `DoNotEnforce` is an assignment setting, not a policy effect.

## Custom policy definitions (151)

**Scope for every row: `mg-alz`.** Mode is the rule's evaluation mode, not a management group. `All` includes resource groups and subscriptions; `Indexed` evaluates resource types that support tags and location. The rule condition further narrows the target.

The first effect is the default; subsequent effects are alternatives. Every parameterized row also allows `Disabled`. **Fixed** means the rule specifies the effect directly. Effect casing is normalized. Read the effect rather than inferring it from the name: for example, `Deny-Sql-minTLS` defaults to `Audit`. An initiative or assignment can supply a different parameter value.

| Name | Display name | Mode | Default / other enabled effects |
| --- | --- | --- | --- |
| `Append-AppService-httpsonly` | AppService append enable https only setting to enforce https setting. | All | Append |
| `Append-AppService-latestTLS` | AppService append sites with minimum TLS version to enforce. | All | Append |
| `Append-KV-SoftDelete` | KeyVault SoftDelete should be enabled | Indexed | Append (fixed) |
| `Append-Redis-disableNonSslPort` | Azure Cache for Redis Append and the enforcement that enableNonSslPort is disabled. | Indexed | Append |
| `Append-Redis-sslEnforcement` | Azure Cache for Redis Append a specific min TLS version requirement and enforce TLS. | Indexed | Append |
| `Audit-AKS-kubenet` | Detect AKS clusters using kubenet network plugin | Indexed | Audit / Deny |
| `Audit-AzureHybridBenefit` | Audit AHUB for eligible VMs | All | Audit |
| `Audit-Disks-UnusedResourcesCostOptimization` | Unused Disks driving cost should be avoided | All | Audit |
| `Audit-MachineLearning-PrivateEndpointId` | Control private endpoint connections to Azure Machine Learning | Indexed | Audit / Deny |
| `Audit-PrivateLinkDnsZones` | Audit or Deny the creation of Private Link Private DNS Zones | Indexed | Audit / Deny |
| `Audit-PublicIpAddresses-UnusedResourcesCostOptimization` | Unused Public IP addresses driving cost should be avoided | All | Audit |
| `Audit-ServerFarms-UnusedResourcesCostOptimization` | Unused App Service plans driving cost should be avoided | All | Audit |
| `Audit-Tags-Mandatory` | Audit for mandatory tags on resources | Indexed | Audit / Deny |
| `Audit-Tags-Mandatory-Rg` | Audit for mandatory tags on resource groups | All | Audit / Deny |
| `Deny-AA-child-resources` | No child resources in Automation Account | Indexed | Deny / Audit |
| `Deny-APIM-TLS` | API Management services should use TLS version 1.2 | All | Deny / Audit |
| `Deny-AppGw-Without-Tls` | Application Gateway should be deployed with predefined Microsoft policy that is using TLS version 1.2 | All | Deny / Audit |
| `Deny-AppGW-Without-WAF` | Application Gateway should be deployed with WAF enabled | Indexed | Deny / Audit |
| `Deny-AppService-without-BYOC` | App Service certificates must be stored in Key Vault | All | Audit / Deny |
| `Deny-AppServiceApiApp-http` | API App should only be accessible over HTTPS | Indexed | Deny / Audit |
| `Deny-AppServiceFunctionApp-http` | Function App should only be accessible over HTTPS | Indexed | Deny / Audit |
| `Deny-AppServiceWebApp-http` | Web Application should only be accessible over HTTPS | Indexed | Deny / Audit |
| `Deny-AzFw-Without-Policy` | Azure Firewall should have a default Firewall Policy | All | Deny / Audit |
| `Deny-CognitiveServices-NetworkAcls` | Network ACLs should be restricted for Cognitive Services | All | Deny / Audit |
| `Deny-CognitiveServices-Resource-Kinds` | Only explicit kinds for Cognitive Services should be allowed | All | Deny / Audit |
| `Deny-CognitiveServices-RestrictOutboundNetworkAccess` | Outbound network access should be restricted for Cognitive Services | All | Deny / Audit |
| `Deny-Databricks-NoPublicIp` | Deny public IPs for Databricks cluster | Indexed | Deny / Audit |
| `Deny-Databricks-Sku` | Deny non-premium Databricks sku | Indexed | Deny / Audit |
| `Deny-Databricks-VirtualNetwork` | Deny Databricks workspaces without Vnet injection | Indexed | Deny / Audit |
| `Deny-EH-minTLS` | Event Hub namespaces should use a valid TLS version | All | Deny / Audit |
| `Deny-EH-Premium-CMK` | Event Hub namespaces (Premium) should use a customer-managed key for encryption | All | Deny / Audit |
| `Deny-FileServices-InsecureAuth` | File Services with insecure authentication methods should be denied | All | Deny / Audit |
| `Deny-FileServices-InsecureKerberos` | File Services with insecure Kerberos ticket encryption should be denied | All | Deny / Audit |
| `Deny-FileServices-InsecureSmbChannel` | File Services with insecure SMB channel encryption should be denied | All | Deny / Audit |
| `Deny-FileServices-InsecureSmbVersions` | File Services with insecure SMB versions should be denied | All | Deny / Audit |
| `Deny-LogicApp-Public-Network` | Logic apps should disable public network access | All | Deny / Audit |
| `Deny-LogicApps-Without-Https` | Logic app should only be accessible over HTTPS | All | Deny / Audit |
| `Deny-MachineLearning-Aks` | Deny AKS cluster creation in Azure Machine Learning | Indexed | Deny / Audit |
| `Deny-MachineLearning-Compute-SubnetId` | Enforce subnet connectivity for Azure Machine Learning compute clusters and compute instances | Indexed | Deny / Audit |
| `Deny-MachineLearning-Compute-VmSize` | Limit allowed vm sizes for Azure Machine Learning compute clusters and compute instances | Indexed | Deny / Audit |
| `Deny-MachineLearning-ComputeCluster-RemoteLoginPortPublicAccess` | Deny public access of Azure Machine Learning clusters via SSH | All | Deny / Audit |
| `Deny-MachineLearning-ComputeCluster-Scale` | Enforce scale settings for Azure Machine Learning compute clusters | Indexed | Deny / Audit |
| `Deny-MachineLearning-HbiWorkspace` | Enforces high business impact Azure Machine Learning Workspaces | Indexed | Deny / Audit |
| `Deny-MachineLearning-PublicAccessWhenBehindVnet` | Deny public access behind vnet to Azure Machine Learning workspace | Indexed | Deny / Audit |
| `Deny-MgmtPorts-From-Internet` | Management port access from the Internet should be blocked | All | Deny / Audit |
| `Deny-MySql-http` | MySQL database servers enforce SSL connections. | Indexed | Deny / Audit |
| `Deny-PostgreSql-http` | PostgreSQL database servers enforce SSL connection. | Indexed | Deny / Audit |
| `Deny-Private-DNS-Zones` | Deny the creation of private DNS | Indexed | Deny / Audit |
| `Deny-Redis-http` | Azure Cache for Redis only secure connections should be enabled | Indexed | Deny / Audit |
| `Deny-Service-Endpoints` | Deny or Audit service endpoints on subnets | All | Deny / Audit |
| `Deny-Sql-minTLS` | Azure SQL Database should have the minimal TLS version set to the highest version | Indexed | Audit / Deny |
| `Deny-SqlMi-minTLS` | SQL Managed Instance should have the minimal TLS version set to the highest version | Indexed | Audit / Deny |
| `Deny-Storage-ContainerDeleteRetentionPolicy` | Storage Accounts should use a container delete retention policy | All | Deny / Audit |
| `Deny-Storage-CopyScope` | Allowed Copy scope should be restricted for Storage Accounts | All | Deny / Audit |
| `Deny-Storage-CorsRules` | Storage Accounts should restrict CORS rules | All | Deny / Audit |
| `Deny-Storage-LocalUser` | Local users should be restricted for Storage Accounts | All | Deny / Audit |
| `Deny-Storage-NetworkAclsBypass` | Network ACL bypass option should be restricted for Storage Accounts | All | Deny / Audit |
| `Deny-Storage-NetworkAclsVirtualNetworkRules` | Virtual network rules should be restricted for Storage Accounts | All | Deny / Audit |
| `Deny-Storage-ResourceAccessRulesResourceId` | Resource Access Rules resource IDs should be restricted for Storage Accounts | All | Deny / Audit |
| `Deny-Storage-ResourceAccessRulesTenantId` | Resource Access Rules Tenants should be restricted for Storage Accounts | All | Deny / Audit |
| `Deny-Storage-ServicesEncryption` | Encryption for storage services should be enforced for Storage Accounts | All | Deny / Audit |
| `Deny-Storage-SFTP` | Storage Accounts with SFTP enabled should be denied | Indexed | Deny / Audit |
| `Deny-StorageAccount-CustomDomain` | Storage Accounts with custom domains assigned should be denied | All | Deny / Audit |
| `Deny-Subnet-Without-Nsg` | Subnets should have a Network Security Group | All | Deny / Audit |
| `Deny-Subnet-Without-Penp` | Subnets without Private Endpoint Network Policies enabled should be denied | All | Deny / Audit |
| `Deny-Subnet-Without-Udr` | Subnets should have a User Defined Route | All | Deny / Audit |
| `Deny-UDR-With-Specific-NextHop` | User Defined Routes with 'Next Hop Type' set to 'Internet' or 'VirtualNetworkGateway' should be denied | All | Deny / Audit |
| `Deny-VNET-Peer-Cross-Sub` | Deny vNet peering cross subscription. | All | Deny / Audit |
| `Deny-VNet-Peering` | Deny vNet peering | All | Deny / Audit |
| `Deny-VNET-Peering-To-Non-Approved-VNETs` | Deny vNet peering to non-approved vNets | All | Deny / Audit |
| `DenyAction-ActivityLogs` | DenyAction implementation on Activity Logs | All | DenyAction (fixed) |
| `DenyAction-DeleteResources` | Do not allow deletion of specified resource and resource type | All | DenyAction |
| `DenyAction-DiagnosticLogs` | DenyAction implementation on Diagnostic Logs. | All | DenyAction (fixed) |
| `Deploy-ASC-SecurityContacts` | Deploy Microsoft Defender for Cloud Security Contacts | All | DeployIfNotExists |
| `Deploy-Budget` | Deploy a default budget on all subscriptions under the assigned scope | All | DeployIfNotExists / AuditIfNotExists |
| `Deploy-Custom-Route-Table` | Deploy a route table with specific user defined routes | Indexed | DeployIfNotExists |
| `Deploy-DDoSProtection` | Deploy an Azure DDoS Network Protection | All | DeployIfNotExists |
| `Deploy-Diagnostics-AA` | [Deprecated]: Deploy Diagnostic Settings for Automation to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-ACI` | [Deprecated]: Deploy Diagnostic Settings for Container Instances to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-ACR` | [Deprecated]: Deploy Diagnostic Settings for Container Registry to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-AnalysisService` | [Deprecated]: Deploy Diagnostic Settings for Analysis Services to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-ApiForFHIR` | [Deprecated]: Deploy Diagnostic Settings for Azure API for FHIR to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-APIMgmt` | [Deprecated]: Deploy Diagnostic Settings for API Management to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-ApplicationGateway` | [Deprecated]: Deploy Diagnostic Settings for Application Gateway to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-AVDScalingPlans` | [Deprecated]: Deploy Diagnostic Settings for AVD Scaling Plans to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-Bastion` | [Deprecated]: Deploy Diagnostic Settings for Azure Bastion to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-CDNEndpoints` | [Deprecated]: Deploy Diagnostic Settings for CDN Endpoint to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-CognitiveServices` | [Deprecated]: Deploy Diagnostic Settings for Cognitive Services to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-CosmosDB` | [Deprecated]: Deploy Diagnostic Settings for Cosmos DB to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-Databricks` | [Deprecated]: Deploy Diagnostic Settings for Databricks to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-DataExplorerCluster` | [Deprecated]: Deploy Diagnostic Settings for Azure Data Explorer Cluster to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-DataFactory` | [Deprecated]: Deploy Diagnostic Settings for Data Factory to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-DLAnalytics` | [Deprecated]: Deploy Diagnostic Settings for Data Lake Analytics to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-EventGridSub` | [Deprecated]: Deploy Diagnostic Settings for Event Grid subscriptions to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-EventGridSystemTopic` | [Deprecated]: Deploy Diagnostic Settings for Event Grid System Topic to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-EventGridTopic` | [Deprecated]: Deploy Diagnostic Settings for Event Grid Topic to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-ExpressRoute` | [Deprecated]: Deploy Diagnostic Settings for ExpressRoute to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-Firewall` | [Deprecated]: Deploy Diagnostic Settings for Firewall to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-FrontDoor` | [Deprecated]: Deploy Diagnostic Settings for Front Door to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-Function` | [Deprecated]: Deploy Diagnostic Settings for Azure Function App to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-HDInsight` | [Deprecated]: Deploy Diagnostic Settings for HDInsight to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-iotHub` | [Deprecated]: Deploy Diagnostic Settings for IoT Hub to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-LoadBalancer` | [Deprecated]: Deploy Diagnostic Settings for Load Balancer to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-LogAnalytics` | [Deprecated]: Deploy Diagnostic Settings for Log Analytics to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-LogicAppsISE` | [Deprecated]: Deploy Diagnostic Settings for Logic Apps integration service environment to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-MariaDB` | [Deprecated] Diagnostic Settings for MariaDB to Log Analytics Workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-MediaService` | [Deprecated]: Deploy Diagnostic Settings for Azure Media Service to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-MlWorkspace` | [Deprecated]: Deploy Diagnostic Settings for Machine Learning workspace to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-MySQL` | [Deprecated]: Deploy Diagnostic Settings for Database for MySQL to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-NetworkSecurityGroups` | [Deprecated]: Deploy Diagnostic Settings for Network Security Groups to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-NIC` | [Deprecated]: Deploy Diagnostic Settings for Network Interfaces to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-PostgreSQL` | [Deprecated]: Deploy Diagnostic Settings for Database for PostgreSQL to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-PowerBIEmbedded` | [Deprecated]: Deploy Diagnostic Settings for Power BI Embedded to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-RedisCache` | [Deprecated]: Deploy Diagnostic Settings for Redis Cache to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-Relay` | [Deprecated]: Deploy Diagnostic Settings for Relay to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-SignalR` | [Deprecated]: Deploy Diagnostic Settings for SignalR to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-SQLElasticPools` | [Deprecated]: Deploy Diagnostic Settings for SQL Elastic Pools to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-SQLMI` | [Deprecated]: Deploy Diagnostic Settings for SQL Managed Instances to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-TimeSeriesInsights` | [Deprecated]: Deploy Diagnostic Settings for Time Series Insights to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-TrafficManager` | [Deprecated]: Deploy Diagnostic Settings for Traffic Manager to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-VirtualNetwork` | [Deprecated]: Deploy Diagnostic Settings for Virtual Network to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-VM` | [Deprecated]: Deploy Diagnostic Settings for Virtual Machines to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-VMSS` | [Deprecated]: Deploy Diagnostic Settings for Virtual Machine Scale Sets to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-VNetGW` | [Deprecated]: Deploy Diagnostic Settings for VPN Gateway to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-VWanS2SVPNGW` | [Deprecated]: Deploy Diagnostic Settings for VWAN S2S VPN Gateway to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-WebServerFarm` | [Deprecated]: Deploy Diagnostic Settings for App Service Plan to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-Website` | [Deprecated]: Deploy Diagnostic Settings for App Service to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-WVDAppGroup` | [Deprecated]: Deploy Diagnostic Settings for AVD Application group to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-WVDHostPools` | [Deprecated]: Deploy Diagnostic Settings for AVD Host Pools to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-Diagnostics-WVDWorkspace` | [Deprecated]: Deploy Diagnostic Settings for AVD Workspace to Log Analytics workspace | Indexed | DeployIfNotExists |
| `Deploy-FirewallPolicy` | Deploy Azure Firewall Manager policy in the subscription | All | DeployIfNotExists |
| `Deploy-LogicApp-TLS` | Configure Logic apps to use the latest TLS version | Indexed | DeployIfNotExists |
| `Deploy-MySQL-sslEnforcement` | Azure Database for MySQL server deploy a specific min TLS version and enforce SSL. | Indexed | DeployIfNotExists |
| `Deploy-PostgreSQL-sslEnforcement` | Azure Database for PostgreSQL server deploy a specific min TLS version requirement and enforce SSL | Indexed | DeployIfNotExists |
| `Deploy-Private-DNS-CognitiveServices` | Configure Cognitive Services, Azure OpenAI and Azure AI Foundry accounts to use private DNS zones | Indexed | DeployIfNotExists |
| `Deploy-Private-DNS-Generic` | Deploy-Private-DNS-Generic | All | DeployIfNotExists |
| `Deploy-Private-DNS-Generic-MultiZone` | Configure private endpoints that require multiple private DNS zones to use private DNS zones | Indexed | DeployIfNotExists |
| `Deploy-Sql-AuditingSettings` | Deploy SQL database auditing settings | Indexed | DeployIfNotExists |
| `Deploy-SQL-minTLS` | SQL servers deploys a specific min TLS version requirement. | Indexed | DeployIfNotExists |
| `Deploy-Sql-SecurityAlertPolicies` | Deploy SQL Database security Alert Policies configuration with email admin accounts | Indexed | DeployIfNotExists |
| `Deploy-Sql-Tde` | [Deprecated] Deploy SQL Database Transparent Data Encryption | Indexed | DeployIfNotExists |
| `Deploy-Sql-vulnerabilityAssessments` | [Deprecated]: Deploy SQL Database vulnerability Assessments | Indexed | DeployIfNotExists |
| `Deploy-Sql-vulnerabilityAssessments_20230706` | Deploy SQL Database Vulnerability Assessments | Indexed | DeployIfNotExists |
| `Deploy-SqlMi-minTLS` | SQL managed instances deploy a specific min TLS version requirement. | Indexed | DeployIfNotExists |
| `Deploy-Storage-sslEnforcement` | Azure Storage deploy a specific min TLS version requirement and enforce SSL/HTTPS | Indexed | DeployIfNotExists |
| `Deploy-UserAssignedManagedIdentity-VMInsights` | [Deprecated]: Deploy User Assigned Managed Identity for VM Insights | Indexed | DeployIfNotExists / AuditIfNotExists |
| `Deploy-Vm-autoShutdown` | Deploy Virtual Machine Auto Shutdown Schedule | Indexed | DeployIfNotExists (fixed) |
| `Deploy-VNET-HubSpoke` | Deploy Virtual Network with peering to the hub | All | DeployIfNotExists (fixed) |
| `Deploy-Windows-DomainJoin` | Deploy Windows Domain Join Extension with keyvault configuration | Indexed | DeployIfNotExists |
| `Modify-NSG` | Enforce specific configuration of Network Security Groups (NSG) | All | Modify |
| `Modify-UDR` | Enforce specific configuration of User-Defined Routes (UDR) | All | Modify |

`Deploy-Private-DNS-Generic` configures a private DNS zone group for a PaaS private endpoint.

## Custom initiatives (45)

An initiative groups policies; it has no single effect. **Custom / built-in** counts member references, not distinct definitions or assignments. For example, `Require-RG-Tags` references the same built-in twice, once for each required tag.

The last column counts references by effect before assignment overrides. It uses literal member settings, initiative parameter defaults and, where no setting is passed, custom rule defaults. **Built-in default** means the library leaves the effect to Azure and does not include the underlying rule. **Conditional** DNS references use `Disabled` when the relevant zone selection is empty; otherwise they use the effect parameter (default `DeployIfNotExists`).

| Name | Display name | Definition scope | Custom / built-in | Member effects at defaults |
| --- | --- | --- | ---: | --- |
| `Audit-TrustedLaunch` | Audit virtual machines for Trusted Launch support | `mg-alz` | 0 / 2 | Audit: 2 |
| `Audit-UnusedResourcesCostOptimization` | Unused resources driving cost should be avoided | `mg-alz` | 4 / 0 | Audit: 4 |
| `Deny-PublicPaaSEndpoints` | Public network access should be disabled for PaaS services | `mg-alz` | 1 / 45 | Audit: 1, AuditIfNotExists: 1, Deny: 44 |
| `DenyAction-DeleteProtection` | DenyAction Delete - Activity Log Settings and Diagnostic Settings | `mg-alz` | 2 / 0 | DenyAction: 2 |
| `Deploy-AUM-CheckUpdates` | Configure periodic checking for missing system updates on azure virtual machines and Arc-enabled virtual machines | `mg-alz` | 0 / 4 | Built-in default: 4 |
| `Deploy-MDFC-Config_20240319` | Deploy Microsoft Defender for Cloud configuration | `mg-alz` | 1 / 17 | Built-in default: 1, DeployIfNotExists: 17 |
| `Deploy-Private-DNS-Zones` | Configure Azure PaaS services to use private DNS zones | `mg-alz` | 12 / 60 | Conditional: 12, DeployIfNotExists: 60 |
| `Deploy-Sql-Security_20240529` | Deploy SQL Database built-in SQL security configuration | `mg-alz` | 3 / 1 | DeployIfNotExists: 4 |
| `Enforce-ACSB` | Enforce Azure Compute Security Benchmark compliance auditing | `mg-alz` | 0 / 5 | AuditIfNotExists: 2, Built-in default: 3 |
| `Enforce-ALZ-Decomm` | Enforce policies in the Decommissioned Landing Zone | `mg-alz` | 1 / 1 | Built-in default: 1, DeployIfNotExists: 1 |
| `Enforce-ALZ-Sandbox` | Enforce policies in the Sandbox Landing Zone | `mg-alz` | 1 / 1 | Deny: 2 |
| `Enforce-Backup` | Enforce enhanced recovery and backup policies | `mg-alz` | 0 / 6 | Audit: 6 |
| `Enforce-Encryption-CMK_20250218` | Deny or Audit resources without Encryption with a customer-managed key (CMK) | `mg-alz` | 1 / 30 | Audit: 4, AuditIfNotExists: 5, Deny: 22 |
| `Enforce-EncryptTransit_20240509` | [Deprecated]: Deny or Deploy and append TLS requirements and SSL enforcement on resources without Encryption in transit | `mg-alz` | 20 / 18 | Append: 4, Audit: 9, AuditIfNotExists: 2, Deny: 13, DeployIfNotExists: 10 |
| `Enforce-EncryptTransit_20241211` | Deny or Deploy and append TLS requirements and SSL enforcement on resources without Encryption in transit | `mg-alz` | 20 / 17 | Append: 4, Audit: 9, AuditIfNotExists: 2, Deny: 12, DeployIfNotExists: 10 |
| `Enforce-Guardrails-APIM` | Enforce recommended guardrails for API Management | `mg-alz` | 1 / 10 | Deny: 10, DeployIfNotExists: 1 |
| `Enforce-Guardrails-AppServices` | Enforce recommended guardrails for App Service | `mg-alz` | 1 / 18 | Deny: 7, DeployIfNotExists: 7, Modify: 5 |
| `Enforce-Guardrails-Automation` | [Deprecated]: Enforce recommended guardrails for Automation Account | `mg-alz` | 0 / 6 | Audit: 1, Deny: 3, Modify: 2 |
| `Enforce-Guardrails-Automation_20260910` | Enforce recommended guardrails for Automation Account | `mg-alz` | 0 / 5 | Audit: 1, Deny: 2, Modify: 2 |
| `Enforce-Guardrails-BotService` | Enforce recommended guardrails for Bot Service | `mg-alz` | 0 / 4 | Audit: 1, Deny: 3 |
| `Enforce-Guardrails-CognitiveServices` | Enforce recommended guardrails for Cognitive Services | `mg-alz` | 0 / 9 | AuditIfNotExists: 1, Deny: 4, Modify: 4 |
| `Enforce-Guardrails-Compute` | Enforce recommended guardrails for Compute | `mg-alz` | 0 / 3 | Deny: 3 |
| `Enforce-Guardrails-ContainerApps` | Enforce recommended guardrails for Container Apps | `mg-alz` | 0 / 2 | Deny: 2 |
| `Enforce-Guardrails-ContainerInstance` | Enforce recommended guardrails for Container Instance | `mg-alz` | 0 / 1 | Deny: 1 |
| `Enforce-Guardrails-ContainerRegistry` | Enforce recommended guardrails for Container Registry | `mg-alz` | 0 / 12 | Deny: 7, Modify: 5 |
| `Enforce-Guardrails-CosmosDb` | Enforce recommended guardrails for Cosmos DB | `mg-alz` | 0 / 6 | Built-in default: 1, Deny: 2, DeployIfNotExists: 1, Modify: 2 |
| `Enforce-Guardrails-DataExplorer` | Enforce recommended guardrails for Data Explorer | `mg-alz` | 0 / 4 | Deny: 3, Modify: 1 |
| `Enforce-Guardrails-DataFactory` | Enforce recommended guardrails for Data Factory | `mg-alz` | 0 / 5 | Deny: 4, Modify: 1 |
| `Enforce-Guardrails-EventGrid` | Enforce recommended guardrails for Event Grid | `mg-alz` | 0 / 8 | Deny: 3, Modify: 5 |
| `Enforce-Guardrails-EventHub` | Enforce recommended guardrails for Event Hub | `mg-alz` | 0 / 4 | Deny: 3, Modify: 1 |
| `Enforce-Guardrails-KeyVault_20260203` | Enforce recommended guardrails for Azure Key Vault | `mg-alz` | 0 / 29 | Audit: 6, Deny: 18, Disabled: 5 |
| `Enforce-Guardrails-KeyVault-Sup` | Enforce additional recommended guardrails for Key Vault | `mg-alz` | 0 / 2 | Modify: 2 |
| `Enforce-Guardrails-Kubernetes` | Enforce recommended guardrails for Kubernetes | `mg-alz` | 1 / 16 | Audit: 3, Deny: 12, DeployIfNotExists: 2 |
| `Enforce-Guardrails-MachineLearning` | Enforce recommended guardrails for Machine Learning | `mg-alz` | 0 / 14 | Audit: 3, AuditIfNotExists: 1, Deny: 5, enforceSetting: 3, Modify: 2 |
| `Enforce-Guardrails-MySQL` | Enforce recommended guardrails for MySQL | `mg-alz` | 0 / 2 | Deny: 1, DeployIfNotExists: 1 |
| `Enforce-Guardrails-Network_20250326` | [Deprecated]: Enforce recommended guardrails for Network and Networking services | `mg-alz` | 7 / 10 | Built-in default: 3, Deny: 11, Disabled: 2, Modify: 1 |
| `Enforce-Guardrails-Network_20260714` | Enforce recommended guardrails for Network and Networking services | `mg-alz` | 7 / 9 | Built-in default: 3, Deny: 10, Disabled: 2, Modify: 1 |
| `Enforce-Guardrails-OpenAI` | Enforce recommended guardrails for Open AI (Cognitive Service) | `mg-alz` | 2 / 9 | Audit: 1, AuditIfNotExists: 1, Deny: 6, DeployIfNotExists: 2, Modify: 1 |
| `Enforce-Guardrails-PostgreSQL` | Enforce recommended guardrails for PostgreSQL | `mg-alz` | 0 / 2 | DeployIfNotExists: 2 |
| `Enforce-Guardrails-ServiceBus` | Enforce recommended guardrails for Service Bus | `mg-alz` | 0 / 4 | Deny: 3, Modify: 1 |
| `Enforce-Guardrails-SQL` | Enforce recommended guardrails for SQL and SQL Managed Instance | `mg-alz` | 0 / 7 | Built-in default: 1, Deny: 4, DeployIfNotExists: 1, Modify: 1 |
| `Enforce-Guardrails-Storage` | Enforce recommended guardrails for Storage Account | `mg-alz` | 10 / 12 | Deny: 17, DeployIfNotExists: 1, Disabled: 1, Modify: 3 |
| `Enforce-Guardrails-Synapse` | Enforce recommended guardrails for Synapse workspaces | `mg-alz` | 0 / 9 | Audit: 1, Deny: 4, DeployIfNotExists: 1, Modify: 3 |
| `Enforce-Guardrails-VirtualDesktop` | Enforce recommended guardrails for Virtual Desktop | `mg-alz` | 0 / 2 | Modify: 2 |
| `Require-RG-Tags` | Require project and environment tags on resource groups | `mg-landingzones` | 0 / 2 | Built-in default: 2 |