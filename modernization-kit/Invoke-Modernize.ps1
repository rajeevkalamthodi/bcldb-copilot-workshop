param(
    [Parameter(Mandatory)]
    [string[]] $Arguments
)

$ErrorActionPreference = 'Stop'
$savedFlags = $env:COPILOT_CLI_ENABLED_FEATURE_FLAGS
$savedAsync = $env:SDK_ASYNC_EXTENSION_INITIALIZATION
try {
    # Modernize 1.0.95 embeds a CLI without the App's standalone-extension SDK.
    # Scope the compatibility fix to this child invocation; keep auth and approvals.
    if ($savedFlags) {
        $env:COPILOT_CLI_ENABLED_FEATURE_FLAGS = ($savedFlags.Split(',') |
            Where-Object { $_ -notin @('EXTENSIONS', 'SDK_ASYNC_EXTENSION_INITIALIZATION') }) -join ','
    }
    Remove-Item Env:SDK_ASYNC_EXTENSION_INITIALIZATION -ErrorAction SilentlyContinue
    & modernize @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Modernize exited with code $LASTEXITCODE. Review the preceding error before retrying."
    }
}
finally {
    $env:COPILOT_CLI_ENABLED_FEATURE_FLAGS = $savedFlags
    $env:SDK_ASYNC_EXTENSION_INITIALIZATION = $savedAsync
}
