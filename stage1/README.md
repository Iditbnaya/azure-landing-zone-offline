# Stage 1 — Management groups and Azure Policy

**Start here for a new deployment.** Agree on the hierarchy, policy effects, role grants and subscription placement with the tenant owners before planning. The supplied configuration **moves an existing subscription**. `audit` does not prevent that move. For a preview, use `-PlanOnly` or stop after the manual plan.

**Already deployed, even partly?** Stop. Locate the authoritative configuration, state and owner first. An empty folder does not mean an empty tenant. Never initialize a second deployment against the same resources. Use one operator at a time, the original working directory and the `default` workspace. If state has moved to a backend, use its approved operating procedure instead of this local workflow.

## 1. Scope and prerequisites

Terraform creates 11 management groups under the Tenant Root Group, starting at `mg-alz`, plus 35 custom initiatives containing only Azure built-in policies, 91 assignments, role definitions and role assignments. It creates no individual policy definitions. It does not edit existing root policy assignments or create subscriptions. Root policies and permissions still apply through inheritance. This stage does not build networking, monitoring, agents or remote state storage.

**Not an in-place upgrade from v1.0.0.** Review the [omitted controls](../docs/policy-definitions.md) before approval, especially management ports, subnet NSGs, sandbox peering and VM shutdown. The previous release has different policies. Do not use its package or apply this revision over its state.

- **Release ZIP:** verify the approved version and SHA-256 before transfer and after receipt. Extract the whole outer archive to a short, writable, encrypted, access-restricted local path outside sync folders. Keep the directory structure, hidden lockfiles, local modules and ALZ library. Leave the Windows and Linux x64 provider ZIPs packed in `stage1/vendor/providers`. The release includes the neutral `stage1/stages/1-governance/env/prod.tfvars` under its actual filename.
- **Git checkout or generated source ZIP:** not the offline release. Git has `stages/1-governance/env/prod.tfvars.example` and **no `vendor/providers` mirror**. Prefer the release. Otherwise, in a separate protected deployment copy, copy the example beside itself as `prod.tfvars` (remove only `.example`) and restore the complete matching `stage1/vendor/providers` tree from the verified release. Do not use Stage 2's mirror or regenerate the lockfile.
- Install Terraform CLI **>= 1.12, < 2.0** and Azure CLI on `PATH` (`terraform version`, `az version`). Use Windows x64 with PowerShell 7+ (`$PSVersionTable.PSVersion`) or Linux x64 with Bash. The [launcher](Deploy-Stage1.ps1) requires Windows `terraform.exe`. Do not bypass script execution policy.
- Offline means **local dependencies**, not disconnected deployment. Allow approved Microsoft Entra sign-in, Azure management APIs and any required organizational endpoints. Start a dedicated, clean shell in `stage1`, without injected `TF_*`, `ARM_*`, `AZURE_*`, `AZURECLI_*`, `TERRAFORM_CONFIG`, personal provider overrides or extra auto-loaded variables. Check for unexpected state, plans, overrides or `.terraform` before a first install; investigate rather than delete them.
- Activate approved time-limited access first. Sign-in alone grants no rights. Verify the **enabled** management subscription belongs to the target tenant. At the Tenant Root Group and descendant scopes, obtain rights to read and manage the hierarchy, policies, initiatives, assignments, custom roles and role grants. Subscription Owner alone is insufficient. For a move, verify rights on the subscription, old parent and destination, and review changes to inherited access, exclusions and policies. Keep an independent administrative recovery path.
- Have the administrator confirm required Azure resource provider registrations for the selected governance services in the management subscription. AzureRM automatic registration is disabled; the launcher does not register or preflight them. After sign-in, repeat `az provider show --subscription "<management-subscription-id>" --namespace "<required-namespace>" --query registrationState -o tsv` for each applicable registrable namespace. Resolve missing registrations separately with an authorized administrator before planning. Local Terraform providers are unrelated to Azure registration.

## 2. Configure placement and enforcement

Edit only `stages/1-governance/env/prod.tfvars` in the deployment copy. Replace active `<...>` values including brackets, retain quotes, and never enter credentials.

| Input | Decision |
|---|---|
| `parent_management_group_id` | Tenant Root Group ID, the target Entra tenant GUID, not a resource path. |
| `management_subscription_id` | Existing management subscription GUID. Required even without placement. |
| `location` | Approved Azure region code. |
| `policy_enforcement_phase` | Start with `"audit"` unless a separate enforcement review authorized otherwise. |
| `subscription_placement.management.subscription_id` | Repeat the same management subscription GUID for the default move. Keep `management_group_name = "mg-platform-management"`. |

The default destination is `mg-alz` → `mg-platform` → `mg-platform-management`. **If no move is approved on first installation**, replace the entire `subscription_placement` map, including its closing brace, with `subscription_placement = {}`. Do not append a duplicate or remove the top-level subscription ID. Changing placement after an apply can itself move a subscription; it is not an undo switch.

**Audit is not a dry run.** The [audit overrides](stages/1-governance/locals.tf) add 9 assignments to the 56 already set to `DoNotEnforce` in this baseline. Other policies, including inherited denies, can still enforce. Apply still creates resources, grants permissions and performs configured moves. For example, `Req-RG-Tags` at `mg-landingzones` reports missing `Project` or `env` in audit; in `enforce` it can deny resource group creation or updates. Review compliance, exceptions and remediation with owners before separately planning a switch to `enforce`.

## 3. Sign in and choose one path

Run commands individually, in order, in the same shell. **Stop on any error or mismatch**, including native command failures in PowerShell. Substitute the approved IDs from the input file. For all paths, sign in, verify the returned tenant, subscription and `Enabled` status, then complete the registration check above. These commands work in both shells and do not require changing the CLI default.

```powershell
az login --tenant "<tenant-id>"
az account show --subscription "<management-subscription-id>" --query '{tenant:tenantId,subscription:id,state:state}' -o table
```

**Approval gate for every plan:** compare the tenant, management GUID, region, hierarchy, grants, assignment scopes and enforcement modes to the approved design. Check inherited effects on existing resources. Expect `subscription_placement_create["management"]` targeting `mg-platform-management` only for the approved initial move. Stop for unexpected placements, changes, replacements, deletions, incomplete plans or unclear ownership. A plan is not proof of write permissions. With no changes, do not apply.

### A. Windows — scripted PowerShell 7

From `stage1`, preview first:

```powershell
.\Deploy-Stage1.ps1 -PlanOnly
```

The script configures a local mirror, initializes against the read-only lockfile, validates, parses the inputs, checks the account and management placement ID, then plans. It restores session settings and does not switch the CLI default. Review the preview against the gate above. **Stop here for preview only.** After approval, run:

```powershell
.\Deploy-Stage1.ps1
```

Review the **fresh** plan again. Type `yes` (case insensitive) to execute that saved plan, or `no` or Enter to cancel. There is no second Terraform prompt. No changes means no prompt. Skip the manual paths.

Successful `-PlanOnly` runs replace `stage1-preview.tfplan` or `stage1-destroy-preview.tfplan` under `stages/1-governance/.terraform/`, even on no changes. A failed preview can leave an older file. A successful apply removes the corresponding preview. Never apply a stale file; protect and retire previews under your retention policy.

### B. Windows — manual PowerShell 7

From `stage1`, set the verified targets explicitly. Keep the mirror argument on every manual initialization. Stay in the governance directory for subsequent Terraform commands.

```powershell
$ErrorActionPreference = 'Stop'
$env:ARM_TENANT_ID = '<tenant-id>'
$env:ARM_SUBSCRIPTION_ID = '<management-subscription-id>'
$env:CHECKPOINT_DISABLE = '1'
$env:TF_WORKSPACE = 'default'
$mirror = (Resolve-Path -LiteralPath ./vendor/providers).Path
Set-Location ./stages/1-governance
terraform init -input=false -lockfile=readonly "-plugin-dir=$mirror"
if ($LASTEXITCODE) { throw 'Initialization failed.' }
terraform validate
if ($LASTEXITCODE) { throw 'Validation failed.' }
terraform plan -input=false '-var-file=env/prod.tfvars'
if ($LASTEXITCODE) { throw 'Plan failed.' }
```

Stop for preview or continue to the manual approval below.

### C. Linux — manual Bash

From `stage1`, use the same IDs you verified. `az account set` changes the Azure CLI default subscription; restore your previous selection after finishing if necessary.

```bash
set -euo pipefail
umask 077
export ARM_TENANT_ID='<tenant-id>' ARM_SUBSCRIPTION_ID='<management-subscription-id>'
az account set --subscription "$ARM_SUBSCRIPTION_ID"
az account show --query '{tenant:tenantId,subscription:id,state:state}' -o table
export CHECKPOINT_DISABLE=1 TF_WORKSPACE=default
cd stages/1-governance
terraform init -input=false -lockfile=readonly -plugin-dir="$PWD/../../vendor/providers"
terraform validate
terraform plan -input=false -var-file=env/prod.tfvars
```

### Manual approval — B or C only

**Stop after plan for preview only.** Manual Terraform does not perform the launcher's target checks. After the approval gate, from `stages/1-governance` in the same shell, run:

```bash
terraform apply '-var-file=env/prod.tfvars'
```

This command works in either shell. Review the newly calculated plan again; enter exactly `yes` only if still approved, otherwise `no`. Do not use automatic approval.

## 4. Verify, protect and hand off

1. After any apply, including partial failure, preserve the original directory and securely back up `stages/1-governance/terraform.tfstate` and any recovery files. Restrict and encrypt backups. Never commit, sync, redistribute or send state, inputs, plans or full logs. Share only redacted error text and change counts.
2. On success repeat the scripted preview from `stage1`, or the manual plan from `stages/1-governance` with `env/prod.tfvars`. Expect **No changes**. Confirm all 11 groups, actual subscription parent, role grants and policy assignments in Azure. Allow time for inheritance and compliance evaluation.
3. Close the dedicated shell. Continue with [Stage 2](../stage2/README.md) in a clean terminal. Its state is independent. Never copy Stage 1 state there; creating storage does not migrate either state.

### Troubleshooting

- **Init or checksum error:** check extraction path length, x64 platform, hidden `.terraform.lock.hcl`, local library, modules and matching packed mirror. Restore verified dependencies, not a new state. Do not use registry fallback or upgrade providers to bypass a mismatch.
- **Account, authorization or policy error:** compare CLI tenant, subscription and both placement IDs, role activation and propagation, provider status and inherited policy. Resolve with the scope owner before replanning.
- **Interrupted apply, state lock or unexpected creates:** stop other writers, verify the authoritative state and actual resources with the owner, then review a fresh plan. Do not discard state, force-unlock, import blindly or use destroy as rollback.

## 5. Optional removal — destructive, not a deployment step

Require separate authorization, a verified backup, original state and unchanged inputs. Check dependent workloads and descendant subscriptions first. Review the configured `intermediate_root` placement behavior in [main.alz.tf](stages/1-governance/main.alz.tf); do not assume restoration of the original parent. Agree on destination and inherited access before removing groups, grants and policies.

- **Scripted Windows:** from `stage1` run `.\Deploy-Stage1.ps1 -Destroy -PlanOnly`. After review only, run `.\Deploy-Stage1.ps1 -Destroy`. It requires nonempty local state. Review the fresh deletions and enter the **management subscription ID**, not `yes`; Enter or a mismatch cancels.
- **Manual Windows or Linux:** repeat sign-in and mirror initialization in the original deployment. From the governance directory inspect `terraform state list`; stop for missing, empty or unexpected state. Preview with `terraform plan -destroy '-var-file=env/prod.tfvars'`. Only after approval run `terraform destroy '-var-file=env/prod.tfvars'`, review again and type exactly `yes` to confirm. Preserve any partial state and verify actual placement and access afterward.