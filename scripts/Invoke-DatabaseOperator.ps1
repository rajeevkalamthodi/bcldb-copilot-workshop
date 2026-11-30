param(
    [Parameter(Mandatory)][guid] $SubscriptionId,
    [Parameter(Mandatory)][string] $ResourceGroup,
    [Parameter(Mandatory)][string] $JobName,
    [Parameter(Mandatory)][string] $SqlFile,
    [ValidateSet('postgres', 'branchflow', 'photoalbum')][string] $Database = 'postgres'
)

$ErrorActionPreference = 'Stop'
$sql = Get-Content (Resolve-Path $SqlFile) -Raw
if ([string]::IsNullOrWhiteSpace($sql)) { throw 'The reviewed SQL file is empty.' }
$scope = @('--subscription', "$SubscriptionId", '--resource-group', $ResourceGroup, '--name', $JobName, '--only-show-errors')
$executions = & az containerapp job execution list @scope -o json
if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect existing database-operator executions.' }
if (@(($executions | ConvertFrom-Json) | Where-Object { $_.properties.status -in @('Running', 'Processing') }).Count) {
    throw 'A database-operator execution is already active. Inspect it before starting another.'
}
$templateJson = & az containerapp job show @scope --query properties.template -o json
if ($LASTEXITCODE -ne 0) { throw 'Cannot read the approved operator job template.' }
$template = $templateJson | ConvertFrom-Json
if ($template.containers.Count -ne 1 -or $template.containers[0].name -ne 'database-operator') {
    throw 'This helper only supports the workshop single-container database operator.'
}
$container = $template.containers[0]
$container.env = @($container.env | Where-Object { $_.name -notin @('SQL_BASE64', 'PGDATABASE') }) + @(
    @{ name = 'SQL_BASE64'; value = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($sql)) }
    @{ name = 'PGDATABASE'; value = $Database }
)
$stateDirectory = Join-Path (Split-Path $PSScriptRoot -Parent) '.azure'
New-Item -ItemType Directory -Path $stateDirectory -Force | Out-Null
$templatePath = Join-Path $stateDirectory "local.operator-template-$([guid]::NewGuid().ToString('N')).json"
try {
    $template | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $templatePath -Encoding utf8NoBOM
    $execution = & az containerapp job start @scope --yaml $templatePath --query name -o tsv
    if ($LASTEXITCODE -ne 0 -or -not $execution) { throw 'Database-operator execution was not confirmed. Do not blindly retry.' }
    Write-Output "Started SQL execution: $execution"
    $deadline = [DateTime]::UtcNow.AddMinutes(7)
    $status = 'Unknown'
    do {
        Start-Sleep -Seconds 10
        $executions = & az containerapp job execution list @scope -o json
        if ($LASTEXITCODE -ne 0) { throw "Cannot read execution $execution. Inspect it before retrying." }
        $current = ($executions | ConvertFrom-Json) | Where-Object name -EQ $execution
        if ($current) { $status = $current.properties.status }
    } while ($status -notin @('Succeeded', 'Failed', 'Stopped', 'Canceled', 'Degraded') -and [DateTime]::UtcNow -lt $deadline)
    & az containerapp job logs show @scope --execution $execution --container database-operator --tail 100 --format text
    if ($LASTEXITCODE -ne 0) { throw "Execution $execution is $status, but logs could not be retrieved. Verify the SQL outcome before retrying." }
    if ($status -ne 'Succeeded') { throw "SQL execution $execution ended with status $status. No automatic SQL retry was performed." }
    Write-Output "SQL execution succeeded: $execution"
}
finally {
    if (Test-Path -LiteralPath $templatePath) { Remove-Item -LiteralPath $templatePath -Force }
}
