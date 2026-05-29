param(
    [Parameter(Mandatory=$true)]
    [string]$QtBin,

    [Parameter(Mandatory=$true)]
    [string]$ExePath,

    [string]$DeployDir,

    [string[]]$QmlDir = @(),

    [switch]$WebEngine,

    [switch]$DebugBuild,

    [switch]$IncludeTranslations,

    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Resolve-ExistingPath {
    param([Parameter(Mandatory=$true)][string]$Path)

    if (!(Test-Path -LiteralPath $Path)) {
        throw "Path not found: $Path"
    }

    return (Resolve-Path -LiteralPath $Path).Path
}

$qtBinPath = Resolve-ExistingPath $QtBin
$sourceExe = Resolve-ExistingPath $ExePath
$windeployqt = Join-Path $qtBinPath "windeployqt.exe"

if (!(Test-Path -LiteralPath $windeployqt)) {
    throw "windeployqt not found: $windeployqt"
}

$targetExe = $sourceExe

if (![string]::IsNullOrWhiteSpace($DeployDir)) {
    if (!(Test-Path -LiteralPath $DeployDir)) {
        New-Item -ItemType Directory -Path $DeployDir | Out-Null
    }

    $deployPath = (Resolve-Path -LiteralPath $DeployDir).Path
    $targetExe = Join-Path $deployPath (Split-Path -Leaf $sourceExe)
    Copy-Item -LiteralPath $sourceExe -Destination $targetExe -Force
}

$deployArgs = @()
$deployArgs += $(if ($DebugBuild) { "--debug" } else { "--release" })
$deployArgs += "--compiler-runtime"

if (!$IncludeTranslations) {
    $deployArgs += "--no-translations"
}

if ($WebEngine) {
    $deployArgs += "--webengine"
}

foreach ($dir in $QmlDir) {
    $qmlPath = Resolve-ExistingPath $dir
    $deployArgs += "--qmldir"
    $deployArgs += $qmlPath
}

$deployArgs += $targetExe

Write-Host "windeployqt: $windeployqt"
Write-Host "target exe : $targetExe"
Write-Host "arguments  : $($deployArgs -join ' ')"

if ($DryRun) {
    Write-Host "Dry run requested; windeployqt was not executed."
    exit 0
}

& $windeployqt @deployArgs

if ($LASTEXITCODE -ne 0) {
    throw "windeployqt failed with exit code $LASTEXITCODE"
}

Write-Host "Qt dependencies deployed successfully."
