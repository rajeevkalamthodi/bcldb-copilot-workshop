[CmdletBinding(DefaultParameterSetName = 'Local')]
param(
    [Parameter(Mandatory)][guid] $SubscriptionId,
    [Parameter(Mandatory, ParameterSetName = 'Local')][string] $ServerHost,
    [Parameter(Mandatory, ParameterSetName = 'Local')][string] $AdminPrincipalName,
    [Parameter(Mandatory, ParameterSetName = 'Cloud')][string] $ResourceGroup,
    [Parameter(Mandatory, ParameterSetName = 'Cloud')][string] $OperatorJobName,
    [Parameter(Mandatory)][ValidateSet('branchflow','photoalbum')][string] $Database,
    [Parameter(Mandatory)][ValidatePattern('^[a-z][a-z0-9_]{2,40}$')][string] $RuntimeRole,
    [Parameter(Mandatory)][guid] $RuntimeObjectId,
    [Parameter(Mandatory)][string] $SchemaFile,
    [Parameter(Mandatory)][string] $GrantFile
)

$ErrorActionPreference = 'Stop'
$schema = Get-Content (Resolve-Path $SchemaFile) -Raw
$grants = Get-Content (Resolve-Path $GrantFile) -Raw
$roleSql = @"
SELECT pgaadauth_create_principal_with_oid('$RuntimeRole', '$RuntimeObjectId', 'service', false, false)
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$RuntimeRole');
GRANT CONNECT ON DATABASE $Database TO $RuntimeRole;
"@
if ($PSCmdlet.ParameterSetName -eq 'Cloud') {
    $stateDirectory = Join-Path (Split-Path $PSScriptRoot -Parent) '.azure'
    New-Item -ItemType Directory -Path $stateDirectory -Force | Out-Null
    $sqlPath = Join-Path $stateDirectory "local.initialize-$Database-$([guid]::NewGuid().ToString('N')).sql"
    try {
        @"
\set ON_ERROR_STOP on
$roleSql
\connect $Database
$schema
\set runtime_role $RuntimeRole
$grants
"@ | Set-Content -LiteralPath $sqlPath -Encoding utf8NoBOM
        & (Join-Path $PSScriptRoot 'Invoke-DatabaseOperator.ps1') -SubscriptionId $SubscriptionId `
            -ResourceGroup $ResourceGroup -JobName $OperatorJobName -SqlFile $sqlPath
        Write-Output "Initialized $Database with restricted runtime role $RuntimeRole."
    }
    finally {
        if (Test-Path -LiteralPath $sqlPath) { Remove-Item -LiteralPath $sqlPath -Force }
    }
    return
}
$tokenJson = & az account get-access-token --subscription $SubscriptionId --resource-type oss-rdbms -o json
if ($LASTEXITCODE -ne 0) { throw 'Cannot acquire the target subscription PostgreSQL access token.' }
$savedPassword = $env:PGPASSWORD
try {
    $env:PGPASSWORD = ($tokenJson | ConvertFrom-Json).accessToken
    $connection = "host=$ServerHost port=5432 dbname=postgres user=$AdminPrincipalName sslmode=verify-full sslrootcert=/etc/ssl/certs/ca-certificates.crt connect_timeout=20"
    $roleSql | docker run --rm -i --env PGPASSWORD postgres:16 psql "$connection" -v ON_ERROR_STOP=1
    if ($LASTEXITCODE -ne 0) { throw 'Managed identity role mapping failed.' }

    $connection = "host=$ServerHost port=5432 dbname=$Database user=$AdminPrincipalName sslmode=verify-full sslrootcert=/etc/ssl/certs/ca-certificates.crt connect_timeout=20"
    $schema | docker run --rm -i --env PGPASSWORD postgres:16 psql "$connection" --no-psqlrc -v ON_ERROR_STOP=1
    if ($LASTEXITCODE -ne 0) { throw 'Schema initialization failed. Inspect the operator output before retrying.' }
    $grants | docker run --rm -i --env PGPASSWORD postgres:16 psql "$connection" --no-psqlrc -v ON_ERROR_STOP=1 -v "runtime_role=$RuntimeRole"
    if ($LASTEXITCODE -ne 0) { throw 'Runtime grants failed. Do not start the application with administrator privileges.' }
    Write-Output "Initialized $Database with restricted runtime role $RuntimeRole."
}
finally {
    $env:PGPASSWORD = $savedPassword
    $tokenJson = $null
}
