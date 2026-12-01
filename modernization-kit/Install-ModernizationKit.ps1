<#
.SYNOPSIS
Copy the afternoon modernization kit into your PhotoAlbum-Java clone.

.EXAMPLE
# From the root of your PhotoAlbum-Java clone:
& ..\bcldb-copilot-workshop\modernization-kit\Install-ModernizationKit.ps1
#>
param([string] $Target = (Get-Location).Path)

$ErrorActionPreference = 'Stop'
$Target = (Resolve-Path $Target).Path
$pom = Join-Path $Target 'pom.xml'
if (-not (Test-Path $pom) -or (Get-Content $pom -Raw) -notmatch '<artifactId>photo-album</artifactId>') {
    throw "Run this from the root of your PhotoAlbum-Java clone (pom.xml with artifactId photo-album). Current: $Target"
}
if (Test-Path (Join-Path $Target 'docs\modernization\brief.md')) {
    throw 'docs\modernization\brief.md already exists. The kit is already installed; your edits were kept.'
}

$copies = [ordered]@{
    'brief.md'                                  = 'docs\modernization\brief.md'
    'assessment-full.yaml'                      = 'docs\modernization\assessment-full.yaml'
    'synthetic-photo.png'                       = 'docs\modernization\fixtures\synthetic-photo.png'
    'photoalbum-grants.sql'                     = 'docs\modernization\photoalbum-grants.sql'
    'skills\workshop-readiness-contract\SKILL.md' = '.github\skills\workshop-readiness-contract\SKILL.md'
}
foreach ($source in $copies.Keys) {
    $destination = Join-Path $Target $copies[$source]
    New-Item -ItemType Directory (Split-Path $destination) -Force | Out-Null
    Copy-Item (Join-Path $PSScriptRoot $source) $destination
    Write-Output "Added $($copies[$source])"
}
Write-Output ''
Write-Output 'Kit installed. Next: review docs\modernization\brief.md, then commit:'
Write-Output '  git add docs .github; git commit -m "Add BCLDB modernization brief and kit"'
