# Stage 2 — Tools network and private Terraform state storage

**First local bootstrap only.** Complete [Stage 1](../stage1/README.md) checks or obtain approval for equivalent existing governance. Confirm subscription placement and effective policies permit these resources. Stage 2 does not run Stage 1, move subscriptions or alter governance policy. It starts with its own local state. Never copy Stage 1 state into this directory.

**Existing or partially deployed infrastructure? Stop.** An empty folder is not evidence of a new environment. Locate the owner, original inputs, authoritative state and backend before proceeding. Do not rerun the bootstrap launcher, delete state, rename deployed resources or extract a fresh copy to bypass checks. See recovery below. Adding agents or identities later is an approved change against existing state, not another bootstrap.

## 1. Prepare the workstation and obtain approvals

- **Release ZIP:** verify the approved version and SHA-256 before transfer and after receipt. Extract the whole outer archive to a short, writable, encrypted, access-controlled local path outside sync folders. Work in `stage2`, never `modules`. The release includes neutral `terraform.tfvars`, `.terraform.lock.hcl`, local modules and `vendor/providers`. Keep the nested Windows and Linux x64 provider archives zipped.
- **Git checkout or generated source ZIP:** contains `terraform.tfvars.example`, not the active input or `vendor/providers`. Prefer the release. Otherwise in a separate protected deployment copy, copy the template as `stage2/terraform.tfvars` (remove only `.example`) and restore the matching complete `stage2/vendor/providers` tree from the verified release. Do not substitute the Stage 1 mirror or rewrite lockfiles.
- Windows x64 with PowerShell 7+ or Linux x64 with Bash and `sha256sum`. The [launcher](Deploy-Stage2.ps1) requires PowerShell 7+, not Windows PowerShell 5.1. Respect script policy. Install Terraform CLI **>= 1.12, < 2.0** and Azure CLI on `PATH`; check `terraform version` and `az version`. Allow approved Entra sign-in and Azure API access. Offline dependencies do **not** make deployment disconnected.
- One operator, dedicated clean shell, `default` workspace and implicit local backend only. Before first use check for previous plans, `.terraform`, state or backups, extra auto-loaded variables, JSON/override files, backend/cloud blocks, personal Terraform provider overrides or alternate credentials. Investigate unexpected files; do not delete them to pass checks. Do not set `TF_*`, `ARM_*`, `AZURE_*`, `AZURECLI_*` or `TERRAFORM_CONFIG` before starting.
- Activate approved rights in the target tenant. Both subscriptions must be **Enabled**. Verify read access to subscriptions and registration status, rights to create resource groups, networks, storage, private endpoints and the management lock in Tools, and rights to connect to the existing Hub and link/join existing DNS zones in Hub. Include role assignment write access at each requested scope, optional compute/identity permissions and provider registration rights only as needed. Deployment rights and Blob data rights are separate. Check inherited policy, naming, regional availability, quota, cost, approver and backup owner before proceeding.

## 2. Fill in `terraform.tfvars`

Edit only this file. Replace every active `<...>` including brackets, preserve quotes and lists, and uncomment only approved options. Never put credentials, tokens, account keys or private keys here. Review [inputs](variables.tf), [module wiring](main.tf) and [outputs](outputs.tf) if needed.

| Inputs | Required decision |
|---|---|
| `tenant_id`, `tools_subscription_id`, `hub_subscription_id` | Entra directory GUID, subscription for new resources, subscription hosting **both** existing Hub and DNS zones. Tools and Hub may be the same. Split Hub/DNS subscriptions require a design change, not just input edits. |
| `location`, `location_short`, `tags` | Lowercase region code without spaces for new resources, short lowercase naming code and approved `Project` and `env` values. The Hub can be in another region. |
| `vnet_address_space`, `subnets` | Approved IPv4 network CIDRs. Allocate `agents` even without machines and `private_endpoints`. Keep `managed_pool = ""` except for `mdp`. Use network boundaries and disjoint ranges; each subnet must fit entirely within one VNet range. Check all connected networks separately; Terraform cannot detect external overlap. |
| `virtual_hub_id` | Full existing Virtual Hub resource ID from Properties, not the Virtual WAN ID or Hub name. |
| `internet_security_enabled` | Explicit network-owner decision. Template `false` is not a routing guarantee. Use `true` only for approved default-route propagation from the Hub. Verify return routes, association, propagation, Routing Intent, inspection and egress. No Hub, firewall or central routing policy is created. Default NSGs do not guarantee subnet isolation. |
| `private_dns_zone_ids.blob` | Full ID of the existing `privatelink.blob.core.windows.net` zone in the Hub subscription. No new zone is created. Confirm record ownership and avoid conflicts with Policy or external automation. |
| `dns_servers`, `link_vnet_to_private_dns_zones` | `[]` uses Azure DNS. `true` adds a VNet link per supplied zone. Use `false` only with verified alternative resolution or externally managed links. Even then the endpoint DNS zone group still manages the Blob A record. |
| `state_storage_account_name`, `state_storage_replication` | New globally unique account, 3–24 lowercase letters or digits. Confirm `ZRS` support or explicitly approve `LRS`; do not silently reduce resilience. |
| `state_containers`, `bootstrap_allowed_public_ips` | Default container `tfstate`; otherwise supply a nonempty list of unique nonblank names. The first appears in `state_backend`. Keep public IPs `[]` to disable public access. |
| `state_operator_principal_ids` | Replace the placeholder with approved Entra group object IDs for **account-wide** `Storage Blob Data Contributor`, or `[]` for no such grants. For container-only access use `[]` and the scoped procedure below. |

**Private paths:** coordinate DNS and HTTPS separately for the workstation and each future agent. With corporate DNS, use approved resolver IPs and verify forwarding for `blob.core.windows.net` to the correct inbound endpoint and private zone link on the resolver VNet. A Tools link alone cannot fix custom DNS. With Azure DNS normally use the Tools VNet link. This stage creates no resolver or forwarding rules. Test an approved existing private service beforehand if available. Verify the actual new account after deployment. Never open public access to work around DNS.

### Baseline and optional components

Keep `agent_platform = "none"`, `azure_devops = null`, `pipeline_identities = {}` for infrastructure only. With one Blob zone and link, one container, no operator grants and private access only, expect **16 creates, 0 changes, 0 destroys** on a clean install:

| Area | Expected resources |
|---|---|
| Network (10) | Resource group, VNet, two subnets, two NSGs, two NSG associations, Hub connection and DNS link. |
| Storage (5) | Resource group, account, private container, Blob private endpoint with zone group, `CanNotDelete` account lock. |
| Identities (1) | Empty resource group. No agent group, machines or pipeline identities by default. |

Other choices change counts. Inspect every creation, especially shared Hub/DNS changes and grants. Optional components are part of this same configuration and state:

- **Names:** before first install only, uncomment both braces of `resource_names` and selected keys from the template. Omitted keys keep defaults. Names do not enable features or adopt resources. Use new, distinct resource groups; no sharing. Later renaming or removing overrides can replace resources and dependencies.
- **`vmss`:** choose an approved `agent_vm_size`, `agent_admin_ssh_public_key` (public key content only) and preferably a replicated, readable Linux Compute Gallery `agent_image_id` ending in `/versions/major.minor.patch` with numeric components. Omission uses Marketplace. Check image tooling (Git, Terraform, Azure CLI), quota and private egress for registration, updates and repositories. Expect a separate agent group and private Linux scale set initially at zero instances. `agent_max_count` does not limit VMSS. Pool registration is separate.
- **`mdp`:** instead of VMSS, allocate a dedicated `managed_pool` subnet, supply `devops_infrastructure_principal_id` (enterprise application object ID), positive integer `agent_max_count` and Azure DevOps details. Approve regional support, delegation, NSG association, network permissions, agent group, Dev Center, project and Managed DevOps Pool.
- **Identities or `mdp`:** replace `azure_devops = null` with the template object, not a second assignment. Supply organization name, organization GUID (not tenant ID) and project. Pipeline identities are independent of agent mode. Use stable map keys, case-insensitively unique `service_connection_name` values and explicit roles with full scopes. Optional `identity_name` changes only the Azure name (default `id-<service_connection_name>`). Verify federation issuer and subject. Each entry adds a managed identity, federated credential and configured grants. `state_access` defaults to `false`; `true` explicitly grants Blob data write access. Check inherited rights too. No service connection is created and no pipeline is run.

## 3. Sign in and check registration

Use one dedicated terminal in `stage2`. Run blocks separately and stop on **any** error or mismatch. Replace placeholders from the input file. With an approved Azure CLI login, verify both accounts; sign in first if needed. These lines work in either shell.

```powershell
az login --tenant "<tenant-id>"
az account show --subscription "<tools-subscription-id>" --query '{tenant:tenantId,subscription:id,state:state}' -o table
az account show --subscription "<hub-subscription-id>" --query '{tenant:tenantId,subscription:id,state:state}' -o table
```

Compare both IDs and tenant to the approved record, not just the CLI default. Check each applicable pair before planning. Combine requirements if the subscription is shared.

| Subscription | When | Azure resource provider namespaces |
|---|---|---|
| Tools | Always | `Microsoft.Network`, `Microsoft.Storage` |
| Tools | Pipeline identities | `Microsoft.ManagedIdentity` |
| Tools | VMSS | `Microsoft.Compute` |
| Tools | MDP | `Microsoft.DevCenter`, `Microsoft.DevOpsInfrastructure` |
| Hub | Always | `Microsoft.Network` |

```powershell
az provider show --subscription "<subscription-id>" --namespace "<namespace>" --query registrationState -o tsv
```

Manual paths require **Registered** for every pair. Otherwise stop and have an authorized administrator complete registration separately. The launcher checks the list itself. CLI failure or unexpected status stops both launcher modes. `-PlanOnly` warns for `NotRegistered` or `Registering`, never registers and still attempts planning, which may fail. Normal mode stops if any registration is pending. Otherwise, for missing registrations it requests exact `REGISTER` once for the entire displayed list, runs `az provider register --wait` per pair and rechecks status. **Registration is a separate subscription write before planning and persists even if you cancel `APPLY`.** Decline if not explicitly authorized.

## 4. Preview and approve — choose one route

**Review gate for all routes:** confirm tenant, Tools, Hub, regions, names, CIDRs, routing, DNS, public access disabled, replication, role scopes, identities and images. Require a complete plan with only expected creates, reads and no-ops, `0 to change` and `0 to destroy`. Reject imports, updates, replacements, deferred or unknown actions, missing resources or unclear targets. If nothing changes, do not apply. Validation and planning do not prove write access, connectivity or quotas. Manual paths lack the launcher's automatic plan filtering. A saved plan executes **without another Terraform prompt**. Never reuse a stale plan.

### A. Scripted PowerShell 7

```powershell
./Deploy-Stage2.ps1 -PlanOnly
```

The launcher checks inputs, overrides, state and backend metadata, initializes local modules and locked providers, validates, parses targets, verifies accounts and checks registration. It checks a changed plan for completeness, allowed actions and matching IDs, displays it and retains a sensitive preview under `.terraform/` at the printed path. No changes ends without deployment. **Stop here for preview only.** After approval run:

```powershell
./Deploy-Stage2.ps1
```

Review any separate registration request, then review the **new** plan. If it differs, cancel and obtain approval again. Type exactly `APPLY` only to deploy this plan; anything else cancels. The launcher verifies the file hash before applying. Expect `Apply complete!`. Skip both manual routes and proceed to verification.

### B. Manual Windows PowerShell 7

First-install checks only. Start with the verified CLI login from section 3.

```powershell
$ErrorActionPreference = 'Stop'
if (Get-ChildItem Env: | Where-Object Name -Match '^(TF_|ARM_|AZURE_|AZURECLI_|TERRAFORM_CONFIG$)') { throw 'Use a clean shell.' }
if ((Get-ChildItem -Force -Name) -match '^(.*\.tfstate.*|.*\.tfplan|\.terraform|.*\.auto\.tfvars.*|terraform\.tfvars\.json|.*override\.tf|.*\.tf\.json)$') { throw 'Check ownership and prior files.' }
```

Initialize and verify targets from the auto-loaded inputs. For **post-launcher verification only**, start here, not at the first-install checks.

```powershell
$mirror = (Resolve-Path -LiteralPath ./vendor/providers).Path
$env:CHECKPOINT_DISABLE = '1'
$env:TF_WORKSPACE = 'default'
terraform init -backend=false -input=false -lockfile=readonly "-plugin-dir=$mirror"
if ($LASTEXITCODE) { throw 'Initialization failed.' }
terraform validate
if ($LASTEXITCODE) { throw 'Validation failed.' }
$targets = 'join("|",[var.tenant_id,var.tools_subscription_id,var.hub_subscription_id])' | terraform console -no-color
if ($LASTEXITCODE) { throw 'Cannot read targets.' }
$env:ARM_TENANT_ID,$env:ARM_SUBSCRIPTION_ID,$hub = ($targets | ConvertFrom-Json).Split('|')
foreach ($sub in $env:ARM_SUBSCRIPTION_ID,$hub) {
    $account = az account show --subscription $sub -o json | ConvertFrom-Json
    if ($LASTEXITCODE -or $account.id -ne $sub -or $account.tenantId -ne $env:ARM_TENANT_ID -or $account.state -ne 'Enabled') { throw 'Account mismatch.' }
    $account | Select-Object tenantId,id,state
}
```

For first installation only, confirm Tools then Hub and all registrations before previewing:

```powershell
if ((Read-Host 'Approved targets? Type MATCH') -cne 'MATCH') { throw 'Stopped.' }
$plan = Join-Path $PWD '.terraform/bootstrap.tfplan'
terraform plan -input=false "-out=$plan"
if ($LASTEXITCODE) { throw 'Plan failed.' }
$digest = (Get-FileHash -LiteralPath $plan -Algorithm SHA256).Hash
terraform show $plan
if ($LASTEXITCODE) { throw 'Review failed.' }
```

**Stop for preview.** Only after the review gate and explicit approval, run the entire block in the same session:

```powershell
& {
    if ((Read-Host 'Type APPLY for the reviewed plan') -cne 'APPLY') { throw 'Cancelled.' }
    if (!$digest -or (Get-FileHash -LiteralPath $plan -Algorithm SHA256 -ErrorAction Stop).Hash -ne $digest) { throw 'Plan changed.' }
    terraform apply -input=false $plan
    if ($LASTEXITCODE) { throw 'Preserve state and investigate.' }
}
```

### C. Manual Linux Bash

Use a dedicated Bash session with the verified login from section 3. First-install checks:

```bash
set -euo pipefail
umask 077
if env | grep -E '^(TF_|ARM_|AZURE_|AZURECLI_|TERRAFORM_CONFIG=)' >/dev/null; then echo 'Use a clean shell.'; exit 1; fi
for f in *.tfstate* *.tfplan .terraform *.auto.tfvars* terraform.tfvars.json *override.tf *.tf.json; do
  if [[ -e "$f" ]]; then echo 'Check ownership and prior files.'; exit 1; fi
done
```

Initialize and verify Tools then Hub:

```bash
mirror=$(cd vendor/providers && pwd -P)
export CHECKPOINT_DISABLE=1 TF_WORKSPACE=default
terraform init -backend=false -input=false -lockfile=readonly "-plugin-dir=$mirror"
terraform validate
targets=$(terraform console -no-color <<< 'join("|",[var.tenant_id,var.tools_subscription_id,var.hub_subscription_id])')
IFS='|' read -r ARM_TENANT_ID ARM_SUBSCRIPTION_ID hub <<< "${targets//\"/}"
export ARM_TENANT_ID ARM_SUBSCRIPTION_ID
for sub in "$ARM_SUBSCRIPTION_ID" "$hub"; do
  account=$(az account show --subscription "$sub" --query "join('|', [tenantId,id,state])" -o tsv)
  printf '%s\n' "$account"
  [[ "$account" == "$ARM_TENANT_ID|$sub|Enabled" ]] || exit 1
done
```

Confirm all registrations and approved targets before previewing:

```bash
read -r -p 'Approved targets? Type MATCH: ' answer
[[ "$answer" == MATCH ]] || exit 1
plan="$PWD/.terraform/bootstrap.tfplan"
terraform plan -input=false -out="$plan"
digest=$(sha256sum "$plan")
terraform show "$plan"
```

**Stop for preview.** Only after the review gate and explicit approval, run in the same session:

```bash
read -r -p 'Type APPLY for the reviewed plan: ' answer
[[ "$answer" == APPLY ]] || exit 1
[[ -n "$digest" && "$(sha256sum "$plan")" == "$digest" ]] || exit 1
terraform apply -input=false "$plan"
```

## 5. Preserve state and verify the deployment

1. Immediately preserve `stage2/terraform.tfstate`, backups and recovery files, including after a failed apply. Restrict and encrypt backups. Never commit, sync, redistribute or email used directories, inputs, state, plans or full output. Retire old previews securely. Share only redacted errors and counts.
2. On success, in the same directory and account run `terraform plan -input=false` and expect **No changes**. After the launcher, first repeat **only** the initialization and target-verification block in route B because the launcher restores shell settings. Do not rerun the launcher. Investigate drift instead of applying it.
3. Check `terraform output state_backend` against the actual resource group, account and intended container. Confirm private containers, HTTPS, shared keys and public network access disabled, versioning and 30-day Blob and container soft delete. [Storage configuration](modules/state-storage/main.tf) uses `prevent_destroy` on account and containers while their protected resource declarations remain. Removing code can remove protection. The separate `CanNotDelete` management lock does **not** prevent Blob overwrite or deletion. Neither replaces backups.
4. Check Hub connection `Succeeded`, effective routes in both directions, endpoint `Approved`, its private IP and matching central A record, and any requested VNet links. Record results by source and owner. Mark unavailable agent tests pending, not passed.

### Container-scoped Blob RBAC

Before data tests or migration, use container **Access control (IAM) → Check access** for the migrating identity and every future operator and pipeline. Include groups, inheritance and Terraform grants. Management-plane Owner or Contributor alone does not confer Entra Blob data access. `Storage Blob Data Contributor` permits read, write, lease and deletion. Skip duplicate grants; a narrower grant does not restrict broader inherited access.

Only if missing and separately approved, an administrator with `Microsoft.Authorization/roleAssignments/write` at the target scope can grant an Entra group access to **one container** outside Terraform. Replace both Tools IDs identically, use the group object ID and confirm the intended container (the output shows the first). Record ownership of this manual grant.

```powershell
az role assignment create --subscription "<tools-subscription-id>" --assignee-object-id "<group-object-id>" --assignee-principal-type Group --role "Storage Blob Data Contributor" --scope "/subscriptions/<tools-subscription-id>/resourceGroups/<resource-group>/providers/Microsoft.Storage/storageAccounts/<account>/blobServices/default/containers/<container>"
```

For an approved user use `User` and their object ID; for a managed identity use `ServicePrincipal` and its principal ID, not client ID. Allow propagation, then test as the actual Terraform identity, not the granting administrator.

### Private connectivity and lease checks

From **each** authorized workstation and agent, use the normal account hostname. After replacing `<account>`, run `nslookup "<account>.blob.core.windows.net"`. The final address must equal the verified endpoint IP; a `privatelink` alias alone is insufficient. On Windows run `Test-NetConnection "<account>.blob.core.windows.net" -Port 443` and require `TcpTestSucceeded : True`; on Linux run `nc -vz -w 5 "<account>.blob.core.windows.net" 443`. TCP alone does not prove authorization.

With approval, use a **new disposable Blob only**, never a state key. This Bash example uses Entra login and a short lease. Use a fresh shell with `sha256sum`, `mktemp`, `cmp` and `uuidgen` available. On Windows use an approved Bash environment with its own verified login or perform the equivalent upload, download, compare, acquire and release using Azure CLI in PowerShell. Require successful release before cleanup. Do not log lease IDs.

```bash
set -euo pipefail
umask 077
account='<account>'
container='<container>'
probe="bootstrap-check-$(uuidgen).txt"
tmp=$(mktemp -d)
printf '%s\n' "$probe" > "$tmp/source"
args=(--auth-mode login --account-name "$account" --container-name "$container" --blob-name "$probe")
blob=(--auth-mode login --account-name "$account" --container-name "$container" --name "$probe")
az storage blob upload "${blob[@]}" --file "$tmp/source" --overwrite false -o none
az storage blob download "${blob[@]}" --file "$tmp/readback" -o none
cmp "$tmp/source" "$tmp/readback"
lease=$(az storage blob lease acquire "${args[@]}" --lease-duration 60 -o tsv)
[[ -n "$lease" ]] || exit 1
az storage blob lease release "${args[@]}" --lease-id "$lease" -o none
az storage blob delete "${blob[@]}" -o none
rm -- "$tmp/source" "$tmp/readback"
rmdir -- "$tmp"
```

If testing fails, stop migration. A finite test lease expires after 60 seconds without renewal. Reconcile only the recorded test object with the owner; never break a live lease or remove protections. Soft delete and version retention may retain test data.

### Agents and migration

For VMSS, register the scale set separately in Azure DevOps **Project settings → Agent pools → Add pool**, using an authorized service connection. Start conservatively (for example zero standby, maximum one); for MDP verify project pool access. Compare `terraform output service_connections` to actual trust settings if identities were requested. Restrict pipeline permissions and test repository, Azure and private Blob access from an authorized job.

**Storage creation and `state_backend` output do not migrate state.** Close the dedicated terminal. Plan a separate approved migration only after acceptance: freeze writers, back up each state, specify distinct backend keys per stage and environment, verify Entra access and private connectivity, migrate one state at a time and confirm resource inventory, locking and a no-change plan before enabling automation. Never operate local and remote copies concurrently.

## 6. Troubleshooting and recovery

| Symptom | Safe next step |
|---|---|
| Missing input, provider or checksum mismatch | Check active filename, extraction, x64 architecture, lockfile, modules and matching packed mirror. Do not fall back to public downloads or bypass checks. |
| Target mismatch, registration pending, denied operation | Verify CLI tenant, both subscription IDs, full Hub and zone IDs, role activation, policy, quota and provider status. Wait for pending registration; obtain approval for missing rights. |
| DNS resolves publicly, timeout or Blob 403 | Check endpoint approval, record, forwarding, resolver links, routes and TCP 443 first. Then verify the actual Entra identity, container scope and propagation. Do not enable public access or shared keys. |
| Changed plan, failed apply, existing state or lock | Stop all writers. Preserve the original directory and latest state, reconcile actual resources and ownership, check for active operations and agree on recovery. Never force-unlock, discard state or rerun first-install steps. For updates use the authoritative backend and a separately reviewed change plan. |