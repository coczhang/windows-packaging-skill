param(
    [Parameter(Mandatory=$true)]
    [string]$DeployDir,

    [string]$ExeName = "MyApp.exe",

    [switch]$RequireImageFormats,

    [switch]$RequireSqlDrivers,

    [switch]$RequireTls,

    [switch]$RequireWebEngine,

    [switch]$FailOnDebugArtifacts
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

$errors = 0
$warnings = 0

function Add-Error {
    param([string]$Message)
    Write-Error $Message
    $script:errors++
}

function Add-Warning {
    param([string]$Message)
    Write-Warning $Message
    $script:warnings++
}

function Require-Path {
    param([string]$Path)

    if (!(Test-Path -LiteralPath $Path)) {
        Add-Error "Missing: $Path"
    } else {
        Write-Host "OK: $Path"
    }
}

if (!(Test-Path -LiteralPath $DeployDir)) {
    throw "DeployDir not found: $DeployDir"
}

$deployPath = (Resolve-Path -LiteralPath $DeployDir).Path

Require-Path (Join-Path $deployPath $ExeName)
Require-Path (Join-Path $deployPath "platforms\qwindows.dll")

if ($RequireImageFormats) {
    Require-Path (Join-Path $deployPath "imageformats")
}

if ($RequireSqlDrivers) {
    Require-Path (Join-Path $deployPath "sqldrivers")
}

if ($RequireTls) {
    $tlsPath = Join-Path $deployPath "tls"
    $opensslDlls = @(Get-ChildItem -LiteralPath $deployPath -Filter "libssl*.dll" -ErrorAction SilentlyContinue)
    if (!(Test-Path -LiteralPath $tlsPath) -and $opensslDlls.Count -eq 0) {
        Add-Error "Missing TLS/OpenSSL runtime: expected tls directory or libssl*.dll in $deployPath"
    } else {
        Write-Host "OK: TLS/OpenSSL runtime found"
    }
}

if ($RequireWebEngine) {
    $webEngineCandidates = @(
        "QtWebEngineProcess.exe",
        "resources",
        "translations"
    )

    foreach ($candidate in $webEngineCandidates) {
        Require-Path (Join-Path $deployPath $candidate)
    }
}

foreach ($optionalDir in @("styles", "multimedia")) {
    $path = Join-Path $deployPath $optionalDir
    if (Test-Path -LiteralPath $path) {
        Write-Host "Found optional plugin directory: $optionalDir"
    }
}

$debugDlls = @(Get-ChildItem -LiteralPath $deployPath -Recurse -Filter "*d.dll" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match "^(Qt5|Qt6|q).+d\.dll$" })

if ($debugDlls.Count -gt 0) {
    $names = ($debugDlls | Select-Object -ExpandProperty FullName) -join "`n"
    if ($FailOnDebugArtifacts) {
        Add-Error "Debug Qt artifacts found in package:`n$names"
    } else {
        Add-Warning "Possible debug Qt artifacts found:`n$names"
    }
}

if ($errors -gt 0) {
    Write-Error "Dependency check failed with $errors error(s) and $warnings warning(s)."
    exit 1
}

Write-Host "Dependency check passed with $warnings warning(s): $deployPath"
