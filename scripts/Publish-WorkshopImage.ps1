param(
    [Parameter(Mandatory)][guid] $SubscriptionId,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9]{5,50}$')][string] $RegistryName,
    [Parameter(Mandatory)][ValidateSet('branchflow','photoalbum','guide','database-operator')][string] $Repository,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9_.-]{0,100}$')][string] $Tag,
    [Parameter(Mandatory)][string] $ContextPath,
    [string] $Dockerfile = 'Dockerfile'
)

$ErrorActionPreference = 'Stop'
$context = (Resolve-Path $ContextPath).Path
$dockerfilePath = Join-Path $context $Dockerfile
if (-not (Test-Path $dockerfilePath -PathType Leaf)) { throw "Dockerfile not found: $dockerfilePath" }
$registry = & az acr show --name $RegistryName --subscription $SubscriptionId --query loginServer -o tsv --only-show-errors
if ($LASTEXITCODE -ne 0 -or -not $registry) { throw 'Cannot resolve the approved Azure Container Registry.' }
$image = "${registry}/${Repository}:${Tag}"

& docker build --platform linux/amd64 --tag $image --file $dockerfilePath $context
if ($LASTEXITCODE -ne 0) { throw 'Image build failed; nothing was pushed.' }
$platform = & docker image inspect $image --format '{{.Os}}/{{.Architecture}}'
if ($LASTEXITCODE -ne 0 -or $platform -ne 'linux/amd64') { throw "Unexpected image platform: $platform" }

& az acr login --name $RegistryName --subscription $SubscriptionId --only-show-errors
if ($LASTEXITCODE -ne 0) { throw 'ACR sign-in failed.' }
& docker push $image
if ($LASTEXITCODE -ne 0) { throw 'Image push failed.' }
$digest = & az acr repository show --name $RegistryName --subscription $SubscriptionId `
    --image "${Repository}:${Tag}" --query digest -o tsv --only-show-errors
if ($LASTEXITCODE -ne 0 -or $digest -notmatch '^sha256:[a-f0-9]{64}$') {
    throw 'Published image digest could not be verified.'
}
Write-Output "Verified deployment image: ${registry}/${Repository}@${digest}"
