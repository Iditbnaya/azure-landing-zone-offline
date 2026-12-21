# Stage 1 policy assignments

Stage 1 creates **97 direct assignments** across seven management groups (MGs). The table counts each assignment once at its own scope, not once per descendant. An initiative is a set of policies and counts as one assignment. See [Policy definitions](policy-definitions.md) for the definitions behind the assignments.

## Reading the inventory

- **Existing versus created:** A GUID identifies an existing public Azure built-in. A named target identifies a custom policy or initiative supplied by the library and created by Stage 1. Both require an assignment at the indicated scope. The governance architecture marks all 11 MGs for creation (`exists: false`); the existing parent above `mg-alz` is outside this inventory.
- **Direct versus inherited:** Descendants inherit ancestor assignments subject to applicability and exclusions. For example, `mg-corp` has four direct assignments and also inherits from `mg-landingzones` and `mg-alz`. Removing an assignment from a child archetype does not cancel an ancestor assignment.
- **Library default** is the assignment template's enforcement mode, using `Default` when omitted. **Stage 1 audit** is the resolved mode after scope-specific overrides. `Default` applies the configured policy effects, which may themselves be audit-only. `DoNotEnforce` allows compliance evaluation without enforcing effects during resource creation or update. Names such as `Deny` and `Enforce` describe intent, not the active mode.

The inventory uses `stage1/vendor/alz-library` with the architecture, archetype additions and removals, and local definitions in `stage1/stages/1-governance/lib`. The audit rules in `stage1/stages/1-governance/locals.tf` switch **10 additional assignments** to `DoNotEnforce`: four at `mg-alz`, five at `mg-landingzones` and one at `mg-corp`. The library already sets 56 to `DoNotEnforce`, so the audit total is **66**, not 10.

## Direct counts by scope

Counts in parentheses are `Default` / `DoNotEnforce` in Stage 1 audit mode.

- `mg-alz`: **12** (8 / 4)
  - `mg-platform`: **32** (4 / 28)
    - `mg-platform-identity`: **3** (3 / 0)
    - `mg-platform-management`, `mg-platform-connectivity` and `mg-platform-security`: **0** each; inherited only
  - `mg-landingzones`: **44** (11 / 33)
    - `mg-corp`: **4** (3 / 1)
    - `mg-online`: **0**; inherited only
  - `mg-sandbox`: **1** (1 / 0)
  - `mg-decommissioned`: **1** (1 / 0)

## Direct assignments

| MG short name | Assignment name | Target type | Target name or built-in ID | Purpose | Library default | Stage 1 audit |
|---|---|---|---|---|---|---|
| mg-alz | Audit-ResourceRGLocation | Policy | 0a914e76-4921-4c19-b460-a2d36003525a | Compare resource and resource group locations | Default | Default |
| mg-alz | Audit-TrustedLaunch | Initiative | Audit-TrustedLaunch | Check VM support for Trusted Launch | Default | Default |
| mg-alz | Audit-UnusedResources | Initiative | Audit-UnusedResourcesCostOptimization | Identify unused resources that incur costs | Default | Default |
| mg-alz | Audit-ZoneResiliency | Initiative | 130fb88f-0fc9-4678-bfe1-31022d71c7d5 | Check resilience to zone failures | Default | Default |
| mg-alz | Deny-Classic-Resources | Policy | 6c112d4e-5bc7-47ae-a041-ea2d9dccd749 | Block classic resource deployments | Default | Default |
| mg-alz | Deny-UnmanagedDisk | Policy | 06a78e20-9358-41c9-923c-fb736d382a4d | Require managed disks for VMs and scale sets | Default | Default |
| mg-alz | Deploy-MDEndpoints | Initiative | e20d08c5-6d64-656d-6465-ce9e37fd0ebc | Deploy the Defender for Endpoint agent (preview) | Default | DoNotEnforce |
| mg-alz | Deploy-MDEndpointsAMA | Initiative | 77b391e3-2d5d-40c3-83bf-65c846b3c6a3 | Integrate Defender for Endpoint with Defender for Cloud | Default | DoNotEnforce |
| mg-alz | Deploy-MDFC-OssDb | Initiative | e77fc0b3-f7e9-4c58-bc13-cb753ed8e46e | Enable threat protection for open-source relational databases | Default | DoNotEnforce |
| mg-alz | Deploy-MDFC-Plans | Initiative | f08c57cd-dbd6-49a4-a85e-9ae77ac959b0 | Configure Defender for Cloud plans | Default | DoNotEnforce |
| mg-alz | Deploy-SvcHealth-BuiltIn | Policy | 98903777-a9f6-47f5-90a9-acaf62ab01a8 | Configure subscription Service Health alerts | Default | Default |
| mg-alz | Enforce-ACSB | Initiative | Enforce-ACSB | Audit Azure Compute Security Baseline compliance | Default | Default |
| mg-platform | Deploy-GuestAttest | Initiative | 281d9e47-d14d-4f05-b8eb-18f2c4a034ff | Configure guest attestation prerequisites for Trusted Launch VMs | Default | Default |
| mg-platform | Enable-AUM-CheckUpdates | Initiative | Deploy-AUM-CheckUpdates | Check Azure and Arc-enabled VMs periodically for missing updates | Default | Default |
| mg-platform | Enforce-ASR | Initiative | Enforce-Backup | Apply enhanced recovery and backup policies | Default | Default |
| mg-platform | Enforce-Encrypt-CMK0 | Initiative | Enforce-Encryption-CMK_20250218 | Apply customer-managed key requirements | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-APIM0 | Initiative | Enforce-Guardrails-APIM | API Management guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-AppServices0 | Initiative | Enforce-Guardrails-AppServices | App Service guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-Automation0 | Initiative | Enforce-Guardrails-Automation_20260910 | Automation account guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-BotService0 | Initiative | Enforce-Guardrails-BotService | Bot Service guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-CogServ0 | Initiative | Enforce-Guardrails-CognitiveServices | Cognitive Services guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-Compute0 | Initiative | Enforce-Guardrails-Compute | Compute guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-ContApps0 | Initiative | Enforce-Guardrails-ContainerApps | Container Apps guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-ContInst0 | Initiative | Enforce-Guardrails-ContainerInstance | Container Instances guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-ContReg0 | Initiative | Enforce-Guardrails-ContainerRegistry | Container Registry guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-CosmosDb0 | Initiative | Enforce-Guardrails-CosmosDb | Cosmos DB guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-DataExpl0 | Initiative | Enforce-Guardrails-DataExplorer | Data Explorer guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-DataFactory0 | Initiative | Enforce-Guardrails-DataFactory | Data Factory guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-EventGrid0 | Initiative | Enforce-Guardrails-EventGrid | Event Grid guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-EventHub0 | Initiative | Enforce-Guardrails-EventHub | Event Hubs guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-KeyVault | Initiative | Enforce-Guardrails-KeyVault_20260203 | Key Vault guardrails | Default | Default |
| mg-platform | Enforce-GR-KeyVaultSup0 | Initiative | Enforce-Guardrails-KeyVault-Sup | Supplementary Key Vault guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-Kubernetes0 | Initiative | Enforce-Guardrails-Kubernetes | Kubernetes guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-MachLearn0 | Initiative | Enforce-Guardrails-MachineLearning | Machine Learning guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-MySQL0 | Initiative | Enforce-Guardrails-MySQL | MySQL guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-Network0 | Initiative | Enforce-Guardrails-Network_20260714 | Networking guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-OpenAI0 | Initiative | Enforce-Guardrails-OpenAI | Azure OpenAI guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-PostgreSQL0 | Initiative | Enforce-Guardrails-PostgreSQL | PostgreSQL guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-ServiceBus0 | Initiative | Enforce-Guardrails-ServiceBus | Service Bus guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-SQL0 | Initiative | Enforce-Guardrails-SQL | SQL guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-Storage0 | Initiative | Enforce-Guardrails-Storage | Storage guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-Synapse0 | Initiative | Enforce-Guardrails-Synapse | Synapse Analytics guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-GR-VirtualDesk0 | Initiative | Enforce-Guardrails-VirtualDesktop | Virtual Desktop guardrails | DoNotEnforce | DoNotEnforce |
| mg-platform | Enforce-Subnet-Private | Policy | 7bca8353-aa3b-429b-904a-9229c4385837 | Require private subnets | DoNotEnforce | DoNotEnforce |
| mg-platform-identity | Deny-MgmtPorts-Internet | Policy | Deny-MgmtPorts-From-Internet | Block Internet access to management ports | Default | Default |
| mg-platform-identity | Deny-Subnet-Without-Nsg | Policy | Deny-Subnet-Without-Nsg | Require a network security group on each subnet | Default | Default |
| mg-platform-identity | Deploy-VM-Backup | Policy | 98d0b9f8-fd90-49c9-88e2-d3baf3b0dd86 | Back up VMs without the exclusion tag to a new Recovery Services vault | Default | Default |
| mg-landingzones | Audit-AppGW-WAF | Policy | 564feb30-bf6a-4854-b4bb-0d2d2d1e6c66 | Check Application Gateway web application firewall coverage | Default | Default |
| mg-landingzones | Deny-IP-forwarding | Policy | 88c0b9da-ce96-4b03-9635-f29a937e2900 | Disable IP forwarding on network interfaces | Default | DoNotEnforce |
| mg-landingzones | Deny-MgmtPorts-Internet | Policy | Deny-MgmtPorts-From-Internet | Block Internet access to management ports | Default | Default |
| mg-landingzones | Deny-Priv-Esc-AKS | Policy | 1c6e92c9-99f0-4e55-9cf2-0c234dc48f99 | Prevent container privilege escalation in Kubernetes | Default | Default |
| mg-landingzones | Deny-Privileged-AKS | Policy | 95edb821-ddaf-4404-9732-666045e056b4 | Block privileged containers in Kubernetes | Default | Default |
| mg-landingzones | Deny-Storage-http | Policy | 404c3081-a854-4457-ae30-26a93ef643f9 | Require secure transfer for storage accounts | Default | Default |
| mg-landingzones | Deny-Subnet-Without-Nsg | Policy | Deny-Subnet-Without-Nsg | Require a network security group on each subnet | Default | DoNotEnforce |
| mg-landingzones | Deploy-GuestAttest | Initiative | 281d9e47-d14d-4f05-b8eb-18f2c4a034ff | Configure guest attestation prerequisites for Trusted Launch VMs | Default | Default |
| mg-landingzones | Deploy-SQL-TDE | Policy | 86a912f6-9a06-4e26-b447-11b16ba8659f | Enable SQL transparent data encryption | Default | Default |
| mg-landingzones | Deploy-SQL-Threat | Policy | 36d49e87-48c4-4f2e-beed-ba4ed02b71f5 | Deploy SQL threat detection | Default | Default |
| mg-landingzones | Deploy-VM-Backup | Policy | 98d0b9f8-fd90-49c9-88e2-d3baf3b0dd86 | Back up VMs without the exclusion tag to a new Recovery Services vault | Default | DoNotEnforce |
| mg-landingzones | Enable-AUM-CheckUpdates | Initiative | Deploy-AUM-CheckUpdates | Check Azure and Arc-enabled VMs periodically for missing updates | Default | Default |
| mg-landingzones | Enforce-ASR | Initiative | Enforce-Backup | Apply enhanced recovery and backup policies | Default | DoNotEnforce |
| mg-landingzones | Enforce-Encrypt-CMK0 | Initiative | Enforce-Encryption-CMK_20250218 | Apply customer-managed key requirements | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-APIM0 | Initiative | Enforce-Guardrails-APIM | API Management guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-AppServices0 | Initiative | Enforce-Guardrails-AppServices | App Service guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-Automation0 | Initiative | Enforce-Guardrails-Automation_20260910 | Automation account guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-BotService0 | Initiative | Enforce-Guardrails-BotService | Bot Service guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-CogServ0 | Initiative | Enforce-Guardrails-CognitiveServices | Cognitive Services guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-Compute0 | Initiative | Enforce-Guardrails-Compute | Compute guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-ContApps0 | Initiative | Enforce-Guardrails-ContainerApps | Container Apps guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-ContInst0 | Initiative | Enforce-Guardrails-ContainerInstance | Container Instances guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-ContReg0 | Initiative | Enforce-Guardrails-ContainerRegistry | Container Registry guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-CosmosDb0 | Initiative | Enforce-Guardrails-CosmosDb | Cosmos DB guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-DataExpl0 | Initiative | Enforce-Guardrails-DataExplorer | Data Explorer guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-DataFactory0 | Initiative | Enforce-Guardrails-DataFactory | Data Factory guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-EventGrid0 | Initiative | Enforce-Guardrails-EventGrid | Event Grid guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-EventHub0 | Initiative | Enforce-Guardrails-EventHub | Event Hubs guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-KeyVault | Initiative | Enforce-Guardrails-KeyVault_20260203 | Key Vault guardrails | Default | Default |
| mg-landingzones | Enforce-GR-KeyVaultSup0 | Initiative | Enforce-Guardrails-KeyVault-Sup | Supplementary Key Vault guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-Kubernetes0 | Initiative | Enforce-Guardrails-Kubernetes | Kubernetes guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-MachLearn0 | Initiative | Enforce-Guardrails-MachineLearning | Machine Learning guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-MySQL0 | Initiative | Enforce-Guardrails-MySQL | MySQL guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-Network0 | Initiative | Enforce-Guardrails-Network_20260714 | Networking guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-OpenAI0 | Initiative | Enforce-Guardrails-OpenAI | Azure OpenAI guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-PostgreSQL0 | Initiative | Enforce-Guardrails-PostgreSQL | PostgreSQL guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-ServiceBus0 | Initiative | Enforce-Guardrails-ServiceBus | Service Bus guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-SQL0 | Initiative | Enforce-Guardrails-SQL | SQL guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-Storage0 | Initiative | Enforce-Guardrails-Storage | Storage guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-Synapse0 | Initiative | Enforce-Guardrails-Synapse | Synapse Analytics guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-GR-VirtualDesk0 | Initiative | Enforce-Guardrails-VirtualDesktop | Virtual Desktop guardrails | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-Subnet-Private | Policy | 7bca8353-aa3b-429b-904a-9229c4385837 | Require private subnets | DoNotEnforce | DoNotEnforce |
| mg-landingzones | Enforce-TLS-SSL-Q225 | Initiative | Enforce-EncryptTransit_20241211 | Require encryption in transit through TLS and SSL settings | Default | Default |
| mg-landingzones | Req-RG-Tags | Initiative | Require-RG-Tags | Require Project and env tags on resource groups | Default | DoNotEnforce |
| mg-corp | Audit-PeDnsZones | Policy | Audit-PrivateLinkDnsZones | Audit Private Link private DNS zones | Default | Default |
| mg-corp | Deny-HybridNetworking | Policy | 6c112d4e-5bc7-47ae-a041-ea2d9dccd749 | Block Virtual WAN, ExpressRoute and VPN gateway deployments | Default | Default |
| mg-corp | Deny-Public-Endpoints | Initiative | Deny-PublicPaaSEndpoints | Disable public network access to PaaS services | Default | DoNotEnforce |
| mg-corp | Deny-Public-IP-On-NIC | Policy | 83a86a26-fd1f-447c-b59d-e51f44264114 | Block public IP addresses on network interfaces | Default | Default |
| mg-sandbox | Enforce-ALZ-Sandbox | Initiative | Enforce-ALZ-Sandbox | Apply sandbox guardrails | Default | Default |
| mg-decommissioned | Enforce-ALZ-Decomm | Initiative | Enforce-ALZ-Decomm | Apply guardrails to decommissioned subscriptions | Default | Default |