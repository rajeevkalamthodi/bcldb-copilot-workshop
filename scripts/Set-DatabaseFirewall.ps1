param(
    [Parameter(Mandatory)][guid] $SubscriptionId,
    [Parameter(Mandatory)][string] $ResourceGroupName,
    [Parameter(Mandatory)][string] $ServerName,
    [Parameter(Mandatory)][string[]] $AppNames,
    [ValidateRange(1,8)][int] $Concurrency = 6
)

$ErrorActionPreference = 'Stop'
$addresses = foreach ($app in $AppNames) {
    $json = & az containerapp show --name $app --resource-group $ResourceGroupName `
        --subscription $SubscriptionId --query properties.outboundIpAddresses -o json
    if ($LASTEXITCODE -ne 0) { throw "Cannot read outbound addresses for $app." }
    $json | ConvertFrom-Json
}
$addresses = @($addresses | Sort-Object -Unique)
if ($addresses.Count -eq 0) { throw 'No outbound addresses were returned; do not open a broad firewall rule.' }
$existingJson = & az postgres flexible-server firewall-rule list --server-name $ServerName `
    --resource-group $ResourceGroupName --subscription $SubscriptionId -o json --only-show-errors
if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect current firewall rules.' }
$existing = @($existingJson | ConvertFrom-Json)
$pending = @()
foreach ($address in $addresses) {
    $ip = [ipaddress]::Parse($address)
    if ($ip.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) {
        throw "Unexpected non-IPv4 outbound address: $address"
    }
    if (-not ($existing | Where-Object { $_.startIpAddress -eq $address -and $_.endIpAddress -eq $address })) {
        $pending += $address
    }
}
Write-Output "$($addresses.Count) exact addresses required; $($pending.Count) missing. Applying at concurrency $Concurrency."
$results = @($pending | ForEach-Object -Parallel {
    $address = $_
    $rule = "workshop-aca-$($address.Replace('.', '-'))"
    $result = & az postgres flexible-server firewall-rule create --server-name $using:ServerName `
        --resource-group $using:ResourceGroupName --subscription $using:SubscriptionId `
        --name $rule --start-ip-address $address --end-ip-address $address `
        --output none --only-show-errors 2>&1
    [pscustomobject]@{ Address = $address; ExitCode = $LASTEXITCODE; Output = ($result -join "`n") }
} -ThrottleLimit $Concurrency)
$failures = @($results | Where-Object ExitCode -ne 0)
if ($failures.Count) {
    $failures | ForEach-Object { Write-Error "Firewall $($_.Address): $($_.Output)" -ErrorAction Continue }
    throw "$($failures.Count) exact-IP firewall writes failed. Keep the successful rules; inspect and rerun."
}
$actualJson = & az postgres flexible-server firewall-rule list --server-name $ServerName `
    --resource-group $ResourceGroupName --subscription $SubscriptionId -o json --only-show-errors
if ($LASTEXITCODE -ne 0) { throw 'Cannot verify resulting firewall rules.' }
$actual = @($actualJson | ConvertFrom-Json)
$missing = @($addresses | Where-Object {
    $address = $_
    -not ($actual | Where-Object { $_.startIpAddress -eq $address -and $_.endIpAddress -eq $address })
})
if ($missing.Count) { throw "$($missing.Count) required exact-IP rules were not verified." }
Write-Output "Verified $($addresses.Count) exact Container Apps outbound addresses. No allow-all rule was added."
