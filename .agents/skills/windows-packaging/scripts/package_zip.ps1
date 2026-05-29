param(
    [Parameter(Mandatory=$true)]
    [string]$DeployDir,

    [Parameter(Mandatory=$true)]
    [string]$OutputZip,

    [switch]$Overwrite
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (!(Test-Path -LiteralPath $DeployDir)) {
    throw "DeployDir not found: $DeployDir"
}

$deployPath = (Resolve-Path -LiteralPath $DeployDir).Path
$outputParent = Split-Path -Parent $OutputZip

if ($outputParent -and !(Test-Path -LiteralPath $outputParent)) {
    New-Item -ItemType Directory -Path $outputParent | Out-Null
}

if ((Test-Path -LiteralPath $OutputZip) -and !$Overwrite) {
    throw "Output ZIP already exists. Pass -Overwrite to replace it: $OutputZip"
}

if (Test-Path -LiteralPath $OutputZip) {
    Remove-Item -LiteralPath $OutputZip -Force
}

$items = Get-ChildItem -LiteralPath $deployPath -Force

if ($items.Count -eq 0) {
    throw "DeployDir is empty: $deployPath"
}

Compress-Archive -Path (Join-Path $deployPath "*") -DestinationPath $OutputZip -CompressionLevel Optimal -Force

Write-Host "ZIP package created: $OutputZip"
