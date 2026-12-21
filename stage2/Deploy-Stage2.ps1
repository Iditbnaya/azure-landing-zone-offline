#requires -Version 7.0
<#
.SYNOPSIS
    First local Stage 2 bootstrap only. Sign in with Azure CLI first.
.PARAMETER PlanOnly
    Keep a sensitive preview for review without applying it.
#>
[CmdletBinding()]
param([switch]$PlanOnly)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

function Get-ProviderState($Subscription, $Namespace) {
    $state = & $az provider show --subscription $Subscription --namespace $Namespace --query registrationState --output tsv
    if ($LASTEXITCODE -or $state -isnot [string] -or $state -notin 'Registered','NotRegistered','Registering') {
        throw "Cannot confirm registration for $Namespace in $Subscription (status: $state). Check Azure CLI access and provider status."
    }
    Write-Host "$Subscription | $Namespace | $state"
    return $state
}

function Confirm-Stage2Providers($Tools, $Hub, $Platform, [bool]$HasIdentities, [bool]$Preview) {
    $required = [ordered]@{}
    $required[$Tools] = @('Microsoft.Network', 'Microsoft.Storage')
    if ($HasIdentities) { $required[$Tools] += 'Microsoft.ManagedIdentity' }
    if ($Platform -eq 'vmss') { $required[$Tools] += 'Microsoft.Compute' }
    if ($Platform -eq 'mdp') { $required[$Tools] += 'Microsoft.DevCenter', 'Microsoft.DevOpsInfrastructure' }
    if ($Hub -ne $Tools) { $required[$Hub] = @('Microsoft.Network') }

    $pending = $false
    $missing = @(foreach ($subscription in $required.Keys) {
        foreach ($namespace in $required[$subscription]) {
            $state = Get-ProviderState $subscription $namespace
            if ($state -eq 'Registering') { $pending = $true }
            if ($state -eq 'NotRegistered') {
                [pscustomobject]@{ Subscription = $subscription; Namespace = $namespace }
            }
        }
    })
    if ($Preview) {
        if ($pending -or $missing.Count) { Write-Warning 'Providers not ready. PlanOnly skips registration; planning may fail.' }
        return
    }
    if ($pending) { throw 'Registration already in progress. Retry after it completes.' }
    if (!$missing.Count) { return }
    Write-Host 'These registrations persist even if you cancel APPLY:'
    foreach ($item in $missing) { Write-Host "$($item.Subscription) | $($item.Namespace)" }
    if ((Read-Host 'Type REGISTER to register the listed providers') -cne 'REGISTER') {
        throw 'Registration cancelled. No deployment started.'
    }
    foreach ($item in $missing) {
        $subscription = $item.Subscription
        $namespace = $item.Namespace
        Write-Host "Registering $namespace in $subscription. This can take several minutes."
        & $az provider register --subscription $subscription --namespace $namespace --wait --output none
        if ($LASTEXITCODE) { throw "Registration failed for $namespace in $subscription. Check provider registration permissions." }
        if ((Get-ProviderState $subscription $namespace) -ne 'Registered') {
            throw "Registration not complete for $namespace in $subscription. Retry later."
        }
    }
}

function Assert-BootstrapPlan($document) {
    if ($document.format_version -notmatch '^1\.\d+$' -or
        $document.errored -isnot [bool] -or $document.errored -or
        $document.complete -isnot [bool] -or !$document.complete -or
        $document.applyable -isnot [bool] -or !$document.applyable -or
        $document.resource_changes -isnot [array] -or !$document.resource_changes.Count -or
        $document.deferred_changes -or $document.action_invocations) {
        throw 'Missing, incomplete or unsupported plan. Nothing applied.'
    }
    foreach ($resource in $document.resource_changes) {
        $actions = $resource.change.actions
        if ($actions -isnot [array] -or $actions.Count -ne 1 -or
            $actions[0] -cnotin 'create','read','no-op' -or $resource.change.importing) {
            throw 'Unsafe plan: deletes, replacements, updates, imports and unknown actions are blocked.'
        }
    }
}

$overrides = @(Get-ChildItem Env: -Name | Where-Object { $_ -match '^(TF_|TERRAFORM_CONFIG$|ARM_|AZURE_|AZURECLI_)' } | Sort-Object)
if ($overrides.Count) {
    throw "Environment overrides detected: $($overrides -join ', '). Use a clean PowerShell session. No changes made."
}
foreach ($file in 'terraform.tfvars','.terraform.lock.hcl') {
    if (!(Test-Path -LiteralPath (Join-Path $PSScriptRoot $file) -PathType Leaf)) { throw "Missing $file" }
}
$inputs = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'terraform.tfvars')
if ($inputs -match '^\s*[^#/\s].*"[^"\r\n]*<[^>]+>') { throw 'Replace active placeholders in terraform.tfvars.' }
foreach ($key in 'tenant_id','tools_subscription_id','hub_subscription_id') {
    if (!($inputs -cmatch "^\s*$key\s*=")) { throw "Missing $key in terraform.tfvars." }
}
$files = Get-ChildItem -LiteralPath $PSScriptRoot -Force -File
if ($files.Name -match '^(terraform\.tfvars\.json|.*\.auto\.tfvars(\.json)?|(.+_)?override\.tf|.*\.tf\.json)$') {
    throw 'Unexpected override or JSON configuration. Use the original flat package.'
}
$config = @($files | Where-Object Name -Like '*.tf')
if (!$config.Count -or ($config | Select-String -Pattern '^\s*(backend|cloud)\b')) {
    throw 'Expected the packaged Terraform configuration with implicit local state only.'
}
if ($files.Name -match '^terraform\.tfstate' -or (Test-Path -LiteralPath "$PSScriptRoot/.terraform/terraform.tfstate")) {
    throw 'Existing state or backend metadata. Stop and verify ownership; do not remove state.'
}
$workspace = Join-Path $PSScriptRoot '.terraform/environment'
if ((Test-Path -LiteralPath $workspace) -and (Get-Content -LiteralPath $workspace -Raw) -cne 'default') {
    throw 'Only the default workspace is supported.'
}
$mirror = Join-Path $PSScriptRoot 'vendor/providers'
if (!(Test-Path -LiteralPath $mirror -PathType Container) -or !(Get-ChildItem -LiteralPath $mirror -Recurse -File)) {
    throw 'Missing or empty provider mirror.'
}
$tf = (Get-Command terraform -CommandType Application | Select-Object -First 1).Source
$az = (Get-Command az -CommandType Application | Select-Object -First 1).Source
$checkpoint = $env:CHECKPOINT_DISABLE
$plan = $null
Push-Location -LiteralPath $PSScriptRoot
try {
    $env:CHECKPOINT_DISABLE = '1'
    $env:TF_WORKSPACE = 'default'
    # Ignore user-level provider development overrides and caches.
    $data = [IO.Directory]::CreateDirectory((Join-Path $PSScriptRoot '.terraform')).FullName
    $rc = Join-Path $data "$([guid]::NewGuid()).tfrc"
    [IO.File]::WriteAllText($rc, 'disable_checkpoint = true')
    $env:TF_CLI_CONFIG_FILE = $rc
    & $tf init -backend=false -input=false -lockfile=readonly "-plugin-dir=$mirror"
    if ($LASTEXITCODE) { throw 'Local initialization failed.' }
    & $tf validate
    if ($LASTEXITCODE) { throw 'Validation failed.' }

    # Use Terraform's HCL parser and the same auto-loaded inputs as plan.
    $expr = 'jsonencode({ids=[var.tenant_id,var.tools_subscription_id,var.hub_subscription_id],platform=var.agent_platform,identities=length(var.pipeline_identities)>0})'
    $result = $expr | & $tf console -no-color
    if ($LASTEXITCODE -or $result -isnot [string]) { throw 'Cannot read target inputs.' }
    $settings = $result | ConvertFrom-Json | ConvertFrom-Json
    if ($settings.platform -cnotin 'none','vmss','mdp' -or $settings.identities -isnot [bool]) {
        throw 'Cannot determine the required Azure providers.'
    }
    $ids = $settings.ids
    if ($ids -isnot [array] -or $ids.Count -ne 3) { throw 'Expected three target IDs.' }
    foreach ($id in $ids) {
        if ($id -notmatch '^[a-f0-9]{8}-(?:[a-f0-9]{4}-){3}[a-f0-9]{12}$' -or [guid]$id -eq [guid]::Empty) {
            throw 'Fill in tenant_id, tools_subscription_id and hub_subscription_id with valid GUIDs.'
        }
    }
    $tenant, $tools, $hub = $ids
    foreach ($sub in $tools, $hub) {
        $account = & $az account show --subscription $sub --output json | ConvertFrom-Json
        if ($LASTEXITCODE -or $account -is [array] -or $account.state -ne 'Enabled' -or
            $account.tenantId -ne $tenant -or $account.id -ne $sub) {
            throw 'Check the existing Azure CLI session, tenant and both enabled subscriptions.'
        }
    }
    $env:ARM_TENANT_ID = $tenant
    $env:ARM_SUBSCRIPTION_ID = $tools
    Write-Host "Tenant: $tenant | Tools: $tools | Hub: $hub"
    Confirm-Stage2Providers $tools $hub $settings.platform $settings.identities $PlanOnly.IsPresent
    $plan = Join-Path $data "$([guid]::NewGuid()).tfplan"
    & $tf plan -input=false -detailed-exitcode "-out=$plan"
    $status = $LASTEXITCODE
    if ($status -notin 0,2) { throw 'Plan failed. Nothing applied.' }
    if ($status -eq 0) { Write-Host 'No changes. Nothing applied.'; return }
    $hash = (Get-FileHash -LiteralPath $plan -Algorithm SHA256).Hash
    $json = & $tf show -json $plan
    if ($LASTEXITCODE) { throw 'Cannot inspect the saved plan.' }
    $doc = ($json -join "`n") | ConvertFrom-Json -AsHashtable -Depth 1024
    Assert-BootstrapPlan $doc
    if ($doc.variables.tenant_id.value -ne $tenant -or $doc.variables.tools_subscription_id.value -ne $tools -or
        $doc.variables.hub_subscription_id.value -ne $hub) { throw 'Plan targets changed.' }
    & $tf show $plan
    if ($LASTEXITCODE) { throw 'Cannot display the saved plan.' }
    if ($PlanOnly) {
        Write-Host "Saved sensitive preview: $plan"
        $plan = $null
        return
    }
    if ((Read-Host 'After review, type APPLY to deploy this exact plan') -cne 'APPLY') {
        Write-Host 'Cancelled.'; return
    }
    if ((Get-FileHash -LiteralPath $plan -Algorithm SHA256).Hash -ne $hash) { throw 'Saved plan changed.' }
    & $tf apply -input=false $plan
    if ($LASTEXITCODE) { throw 'Apply failed. Preserve local state and investigate before recovery.' }
} finally {
    Pop-Location
    [Environment]::SetEnvironmentVariable('CHECKPOINT_DISABLE', $checkpoint)
    Remove-Item Env:TF_WORKSPACE,Env:TF_CLI_CONFIG_FILE,Env:ARM_TENANT_ID,Env:ARM_SUBSCRIPTION_ID -ErrorAction SilentlyContinue
    foreach ($path in $plan, $rc) {
        if ($path) { Remove-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue }
    }
}