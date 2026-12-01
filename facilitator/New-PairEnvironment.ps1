<#
.SYNOPSIS
Facilitator-only: preprovision one participant/pair Azure environment before the workshop.

.DESCRIPTION
Creates the shared foundation (Log Analytics, ACR, Container Apps environment,
PostgreSQL Flexible Server with Entra-only auth, branchflow/photoalbum databases,
one managed identity and placeholder Container App per workload) and the manual
database-operator job used to apply schema and grants.

Runs a what-if preview by default. Add -Deploy after reviewing the preview.
Writes non-secret names to .azure\local.pair-<Prefix>.json for the pair handout.
#>
param(
    [Parameter(Mandatory)][guid] $SubscriptionId,
    [Parameter(Mandatory)][ValidatePattern('^[a-z][a-z0-9-]{2,17}$')][string] $Prefix,
    [Parameter(Mandatory)][string] $ResourceGroupName,
    [string] $Location = 'canadacentral',
    [guid] $AdminObjectId,
    [string] $AdminPrincipalName,
    [ipaddress] $BootstrapIp,
    [switch] $Deploy
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$common = @('--subscription', "$SubscriptionId", '--only-show-errors')
if (-not $AdminObjectId) { $AdminObjectId = az ad signed-in-user show --query id -o tsv }
if (-not $AdminPrincipalName) { $AdminPrincipalName = az ad signed-in-user show --query userPrincipalName -o tsv }
if (-not $BootstrapIp) { $BootstrapIp = [ipaddress](Invoke-RestMethod 'https://api.ipify.org') }

$parameters = @(
    "resourceGroupName=$ResourceGroupName", "location=$Location", "prefix=$Prefix",
    "adminObjectId=$AdminObjectId", "adminPrincipalName=$AdminPrincipalName", "bootstrapIp=$BootstrapIp"
)
& az deployment sub what-if --name "$Prefix-foundation" --location $Location @common `
    --template-file "$root\infra\main.bicep" --parameters @parameters --result-format ResourceIdOnly
if ($LASTEXITCODE -ne 0) { throw 'Foundation preview failed. Nothing has been deployed.' }
if (-not $Deploy) { Write-Output 'Preview only. Re-run with -Deploy after reviewing it.'; return }

$existing = az deployment sub show --name "$Prefix-foundation" @common --query properties.provisioningState -o tsv 2>$null
if ($existing -eq 'Succeeded') {
    Write-Output 'Foundation already provisioned; reusing its outputs.'
    $outputs = az deployment sub show --name "$Prefix-foundation" @common --query properties.outputs -o json | ConvertFrom-Json
}
else {
    foreach ($attempt in 1..2) {
        $json = & az deployment sub create --name "$Prefix-foundation" --location $Location @common `
            --template-file "$root\infra\main.bicep" --parameters @parameters --query properties.outputs -o json
        if ($LASTEXITCODE -eq 0) { break }
        if ($attempt -eq 2) { throw 'Foundation deployment failed twice. Inspect the deployment operations.' }
        Write-Warning 'Foundation deployment failed (PostgreSQL can be briefly busy after creation). Retrying in 90 seconds.'
        Start-Sleep -Seconds 90
    }
    $outputs = $json | ConvertFrom-Json
}
$registry = $outputs.registryName.value

$tag = 'r' + (Get-Date -Format 'yyyyMMddHHmm')
& az acr build --registry $registry @common --platform linux/amd64 `
    --image "database-operator:$tag" "$root\database-operator"
if ($LASTEXITCODE -ne 0) { throw 'Database-operator image build failed.' }
$digest = az acr repository show --name $registry @common --image "database-operator:$tag" --query digest -o tsv
$sql = [Convert]::ToBase64String([IO.File]::ReadAllBytes("$root\database-operator\connectivity.sql"))
$operator = & az deployment group create --name "$Prefix-db-operator" --resource-group $ResourceGroupName @common `
    --template-file "$root\infra\database-operator.bicep" `
    --parameters prefix=$Prefix environmentName=$($outputs.environmentName.value) `
        postgresName=$($outputs.postgresName.value) registryName=$registry `
        image="$($outputs.registryServer.value)/database-operator@$digest" sqlBase64=$sql `
    --query properties.outputs -o json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Database-operator deployment failed.' }

# Exact-IP rules for the environment's outbound addresses (shared by apps and the operator job).
& "$root\scripts\Set-DatabaseFirewall.ps1" -SubscriptionId $SubscriptionId -ResourceGroupName $ResourceGroupName `
    -ServerName $outputs.postgresName.value -AppNames "$Prefix-branchflow"

$handout = [ordered]@{
    subscriptionId = "$SubscriptionId"; resourceGroup = $ResourceGroupName; location = $Location
    registry = $registry; environment = $outputs.environmentName.value
    postgresServer = $outputs.postgresName.value; postgresHost = $outputs.postgresHost.value
    branchflowApp = "$Prefix-branchflow"; branchflowIdentity = "$Prefix-branchflow"
    photoalbumApp = "$Prefix-photoalbum"; photoalbumIdentity = "$Prefix-photoalbum"
    operatorJob = $operator.jobName.value
}
New-Item -ItemType Directory "$root\.azure" -Force | Out-Null
$handout | ConvertTo-Json | Set-Content "$root\.azure\local.pair-$Prefix.json" -Encoding utf8NoBOM
Write-Output 'Pair environment ready. Give the pair only these non-secret values:'
$handout | ConvertTo-Json
Write-Output 'Grant the pair Contributor on this resource group only. Identities, AcrPull and PostgreSQL administrators already exist; the labs create no role assignments.'
