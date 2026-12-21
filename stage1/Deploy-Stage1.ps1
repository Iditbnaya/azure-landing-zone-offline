#requires -Version 7.0
<#
.SYNOPSIS
    Preview, deploy or destroy Stage 1 Azure governance using local Terraform dependencies.
.DESCRIPTION
    Sign in with Azure CLI and fill in stages/1-governance/env/prod.tfvars first.
    Terraform must be installed. Dependencies are local, but Azure access is required.
    Keep stages/1-governance/terraform.tfstate for future runs, even after a partial apply.
.PARAMETER PlanOnly
    Save the latest preview under .terraform and print its path without applying changes.
.PARAMETER Destroy
    Plan removal of resources in the local state. Use -Destroy -PlanOnly for preview.
    Applying the destroy plan requires entering the management subscription ID.
.EXAMPLE
    .\Deploy-Stage1.ps1 -PlanOnly
.EXAMPLE
    .\Deploy-Stage1.ps1
    Review the plan, then type yes to apply or press Enter to cancel.
#>
[CmdletBinding()]
param(
    [switch]$PlanOnly,
    [switch]$Destroy
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false # Terraform returns 2 for a successful plan with changes.
$plan = $null
# Resolve paths from the script, not the directory where PowerShell was opened.
$stage = Join-Path $PSScriptRoot 'stages/1-governance'
$vars = Join-Path $stage 'env/prod.tfvars'
$destroyArgs = @()
if ($Destroy) {
    $stateFile = Join-Path $stage 'terraform.tfstate'
    if (!(Test-Path -LiteralPath $stateFile -PathType Leaf) -or !((Get-Content -LiteralPath $stateFile -Raw | ConvertFrom-Json -AsHashtable -Depth 1024).resources.Count)) {
        throw "Missing or empty Stage 1 state: $stateFile. Check the original deployment directory."
    }
    Write-Warning "DESTROY MODE: review all deletions for state $stateFile, including tenant-wide governance changes."
    $destroyArgs = @('-destroy')
}
# Reject unfinished templates and environment overrides that could change the run.
if (!(Test-Path -LiteralPath $vars -PathType Leaf)) { throw "Missing variables: $vars" }
if (Get-Content -LiteralPath $vars | Where-Object { $_ -match '^\s*[^#/\s].*"<[^>]+>"' }) {
    throw "Replace all active placeholders in $vars before running."
}
if (Get-ChildItem Env: | Where-Object Name -Match '^(TF_CLI_ARGS|ARM_CLIENT_ID$|ARM_USE_(MSI|OIDC)$)') {
    throw 'Start a clean Azure CLI session without injected Terraform arguments or alternate ARM credentials.'
}
# Save the caller's settings so finally can restore them even on cancellation or failure.
$saved = @{}
foreach ($key in 'TF_CLI_CONFIG_FILE','CHECKPOINT_DISABLE','TF_PLUGIN_CACHE_DIR','TF_DATA_DIR','TF_WORKSPACE','ARM_TENANT_ID','ARM_SUBSCRIPTION_ID') {
    $saved[$key] = [Environment]::GetEnvironmentVariable($key)
}
try {
        $tf = (Get-Command terraform.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
        if (!$tf) { throw 'Terraform 1.12 or later (1.x) must already be on PATH.' }
        Write-Host "Using installed Terraform: $tf"
        # Use only the packaged provider mirror. No direct registry fallback is configured.
        # Generate the absolute path on each run because the ZIP can be extracted anywhere.
        $env:CHECKPOINT_DISABLE = '1'
        $env:TF_PLUGIN_CACHE_DIR = $null
        $mirror = (Resolve-Path -LiteralPath "$PSScriptRoot/vendor/providers").Path.Replace('\','/')
        $env:TF_CLI_CONFIG_FILE = Join-Path $PSScriptRoot '.terraform-offline.rc'
        [IO.File]::WriteAllText($env:TF_CLI_CONFIG_FILE, @"
disable_checkpoint = true
provider_installation {
    filesystem_mirror {
        path = "$mirror"
    }
}
"@)
    # Keep plugins and temporary plans in .terraform, separate from the persistent state.
    # Read-only initialization prevents changes to the tested provider lockfile.
    $env:TF_WORKSPACE = 'default'
    $env:TF_DATA_DIR = Join-Path $stage '.terraform'
    & $tf "-chdir=$stage" init -input=false -lockfile=readonly
    if ($LASTEXITCODE) { throw 'Offline initialization failed.' }
    & $tf "-chdir=$stage" validate
    if ($LASTEXITCODE) { throw 'Validation failed.' }

    # Let Terraform parse HCL, including comments and nested placement maps.
    # Base64 keeps the JSON on one line so it can be separated from console messages.
    $expr = 'base64encode(jsonencode({tenant=var.parent_management_group_id, sub=var.management_subscription_id, moves=var.subscription_placement}))'
    $result = $expr | & $tf "-chdir=$stage" console "-var-file=$vars" -no-color
    # State-lock progress can precede the quoted console value on stdout.
    $encoded = @($result | Where-Object { $_ -cmatch '^"[A-Za-z0-9+/]+={0,2}"$' })
    if ($LASTEXITCODE -or $encoded.Count -ne 1) { throw "Cannot read $vars" }
    $target = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encoded[0].Trim('"'))) | ConvertFrom-Json
    foreach ($id in $target.tenant, $target.sub) {
        if ($id -notmatch '^[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$') { throw 'Expected tenant root and management subscription GUIDs.' }
    }
    if ($target.moves.management -and $target.moves.management.subscription_id -ne $target.sub) { throw 'Management placement ID differs from management_subscription_id.' }
    # This layout uses the tenant root GUID as the parent. Verify the subscription
    # belongs to that tenant without switching the user's default Azure CLI account.
    $account = az account show --subscription $target.sub --output json | ConvertFrom-Json
    if ($LASTEXITCODE -or $account.state -ne 'Enabled' -or $account.tenantId -ne $target.tenant -or $account.id -ne $target.sub) {
        throw 'Check Azure CLI login, tenant root ID and management subscription.'
    }
    $env:ARM_TENANT_ID = $target.tenant
    $env:ARM_SUBSCRIPTION_ID = $target.sub
    # Save the exact plan for approval. Detailed exit codes: 0 = no changes, 2 = changes.
    $plan = Join-Path $env:TF_DATA_DIR "stage1-$([guid]::NewGuid()).tfplan"
    $previewName = if ($Destroy) { 'stage1-destroy-preview.tfplan' } else { 'stage1-preview.tfplan' }
    $preview = Join-Path $env:TF_DATA_DIR $previewName
    & $tf "-chdir=$stage" plan -input=false -detailed-exitcode @destroyArgs "-var-file=$vars" "-out=$plan"
    $status = $LASTEXITCODE
    if ($status -notin 0,2) { throw 'Plan failed. Nothing applied.' }
    Write-Host "Tenant: $($target.tenant) | Management: $($target.sub)"
    Write-Host "Subscription placements: $($target.moves | ConvertTo-Json -Compress)"
    # Publish only a successful explicit preview, never a partial plan.
    if ($PlanOnly) {
        [IO.File]::Move($plan, $preview, $true)
        Write-Host "Saved preview (sensitive): $preview"
    }
    if ($status -eq 0 -or $PlanOnly) { Write-Host 'Nothing applied.'; return }
    # Applying a saved plan does not prompt again. A normal yes must never approve destroy.
    if ($Destroy) {
        $answer = ([string](Read-Host "DESTROY Stage 1? Type the management subscription ID ($($target.sub)) or press Enter to cancel")).Trim()
        if ($answer -ne $target.sub) { Write-Host 'Cancelled.'; return }
    } else {
        do {
            $answer = ([string](Read-Host "Deploy to $($target.sub)? Type yes to deploy or no to cancel [no]")).Trim()
            if ($answer -in '', 'no') { Write-Host 'Cancelled.'; return }
        } until ($answer -ieq 'yes')
    }
    & $tf "-chdir=$stage" apply -input=false $plan
    if ($LASTEXITCODE) { throw 'Apply failed. Preserve state and rerun to review a fresh plan.' }
    if (Test-Path -LiteralPath $preview -PathType Leaf) {
        Remove-Item -LiteralPath $preview -Force -ErrorAction Continue
    }
} finally {
    # Clean up only this run's temporary plan, never the saved preview or state.
    foreach ($key in $saved.Keys) { [Environment]::SetEnvironmentVariable($key, $saved[$key]) }
    if ($plan -and (Test-Path -LiteralPath $plan)) { Remove-Item -LiteralPath $plan -Force }
}