# Azure Landing Zone — offline Terraform deployment

Build a management group hierarchy and policy baseline, then connect a tools network to an existing Azure Virtual WAN hub and provision private Terraform state storage. The two stages have separate configurations, approvals and state files.

**Deploying from a restricted workstation?** [Download the latest ALZ-Deployment.zip](https://github.com/Iditbnaya/azure-landing-zone-offline/releases/latest/download/ALZ-Deployment.zip) from a connected machine, not GitHub's automatic *Source code (zip)*. Confirm the [release version and SHA-256](https://github.com/Iditbnaya/azure-landing-zone-offline/releases/latest) match the approved version before and after transfer. For a specific version, use both assets from the same release.

See [third-party notices and provider sources](stage1/THIRD-PARTY-NOTICES.md) for both stages.

Offline refers to Terraform dependencies. The workstation still needs Microsoft Entra sign-in and Azure API access. Install Terraform 1.12 or later (below 2.0) and Azure CLI in advance. Use Windows x64 with PowerShell 7+ for the launchers, or follow the manual PowerShell or Linux x64 Bash instructions. No installers are bundled.

## First deployment

1. Extract the outer ZIP to a short, encrypted, non-synchronized path. Leave provider ZIPs packed. If any resources were deployed previously, including a partial deployment, stop and recover the original state and configuration first.
2. [Stage 1 — Governance](stage1/README.md): fill in `stage1/stages/1-governance/env/prod.tfvars`. Review the hierarchy, inherited policies, role grants and subscription placement. **The template moves the existing management subscription** to `mg-platform-management`. Set `subscription_placement = {}` before the first plan if no move is approved.
3. Preview with `-PlanOnly` or the manual Terraform plan. Review the target tenant and every change before applying. Verify the result, back up Stage 1 state securely and confirm a repeat plan shows no changes.
4. [Stage 2 — Tools network and storage](stage2/README.md): confirm the network, DNS, permissions and storage decisions below. Fill in `stage2/terraform.tfvars`. Start a clean shell and repeat the preview, approval and verification process with separate state.

## Stage 1: what is created

The [architecture](stage1/stages/1-governance/lib/architecture_definitions/governance.alz_architecture_definition.yaml) creates **11 management groups** below an existing parent. Numbers in parentheses are direct policy assignments, not inherited assignments.

```text
Existing parent management group
└── mg-alz (12)
    ├── mg-platform (32)
    │   ├── mg-platform-management (0)
    │   ├── mg-platform-connectivity (0)
    │   ├── mg-platform-identity (3)
    │   └── mg-platform-security (0)
    ├── mg-landingzones (44)
    │   ├── mg-corp (4)
    │   └── mg-online (0)
    ├── mg-sandbox (1)
    └── mg-decommissioned (1)
```

| Object | Reference deployment | What it means |
| --- | ---: | --- |
| [Custom policy definitions](docs/policy-definitions.md) | 151 | Individual rules made available at `mg-alz`. Defining a rule does not assign it. |
| [Custom initiatives](docs/policy-definitions.md) | 45 | Sets of rules: 44 at `mg-alz` and one at `mg-landingzones`. Azure built-ins are referenced, not recreated. |
| [Direct policy assignments](docs/policy-assignments.md) | 97 | An assignment targets one policy or initiative. Descendants can inherit it even with zero direct assignments. |
| Custom role definitions | 5 | Reusable sets of Azure permissions. |
| Policy role assignments | 110 | Grants for policy identities in the reference deployment. Review the actual scopes and roles in your plan. |

**`audit` is not a dry run.** In this baseline, 56 assignments already use `DoNotEnforce` and the audit phase changes 10 more, for 66 total. The other 31 use `Default`, which follows the configured policy effects, not necessarily a deny. The `enforce` phase removes the extra audit overrides; it does not force all rules to deny. Check the [assignment table](docs/policy-assignments.md) before changing phases. Inherited policies outside this project still apply.

## Stage 2: what is created

Bring an existing tools subscription, a Virtual WAN hub, the central Blob private DNS zone, approved non-overlapping address ranges and a DNS resolution path. The hub may be in a different subscription. Confirm routing, security inspection and outbound connectivity with the network owners.

| Component | Resources in the reference configuration |
| --- | --- |
| Resource groups | Three: network, state and identity. The identity group exists even without pipeline identities. |
| Tools network | One VNet, agent and private endpoint subnets, two network security groups and two subnet associations. |
| Shared connectivity | One connection to the existing hub and one VNet link to the existing Blob private DNS zone. A hub connection alone does not guarantee traffic inspection. |
| State storage | One storage account, one private container, one deletion lock and one Blob private endpoint with DNS zone integration. Shared key access is disabled. Public network access is off unless explicitly configured for bootstrap. |

This example totals **16 Terraform-managed resources** with one DNS link, one container, no operator grants, no agents and no pipeline identities. Your plan can differ. Decide whether to grant `Storage Blob Data Contributor` at account scope using `state_operator_principal_ids`. Use `[]` if no such grant is approved. The Stage 2 guide covers narrower container access, private DNS, TCP 443 and Blob read/write/lease tests.

**Optional:** additional containers and DNS links, managed identities with federation and approved role grants, or an agent platform (`vmss` or `mdp`). The Linux VM scale set starts at zero instances. Registering an Azure DevOps elastic pool, creating service connections and running pipelines are separate tasks. The project does not create the hub, firewall, DNS resolver or central DNS zones. It does not migrate state.

## Updates and source layout

Keep both state files, populated inputs, plans and logs outside Git. Never unpack a new release over an active deployment. Compare versions in a separate directory, preserve the correct backend and state for each stage, then review a normal Terraform plan with the deployment owner. The Stage 2 launcher is for first installation only.

The source tree includes local modules, the ALZ library, lockfiles and neutral [Stage 1](stage1/stages/1-governance/env/prod.tfvars.example) and [Stage 2](stage2/terraform.tfvars.example) examples. To assemble a deployment copy, remove only the `.example` suffix on those two files and restore each stage's matching `vendor/providers` mirror from a verified package. Keep all 10 Stage 1 and 4 Stage 2 provider archives in their original relative paths. Validate both stages offline against their read-only lockfiles before releasing. Never package a directory that has been used for deployment.