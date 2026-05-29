param(
    [string]$InnoCompiler,

    [Parameter(Mandatory=$true)]
    [string]$ScriptPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Find-InnoCompiler {
    $candidates = @(
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
        "${env:ProgramFiles(x86)}\Inno Setup 5\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 5\ISCC.exe"
    )

    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return $candidate
        }
    }

    $cmd = Get-Command "ISCC.exe" -ErrorAction SilentlyContinue
    if ($cmd) {
        return $cmd.Source
    }

    return $null
}

if ([string]::IsNullOrWhiteSpace($InnoCompiler)) {
    $InnoCompiler = Find-InnoCompiler
}

if ([string]::IsNullOrWhiteSpace($InnoCompiler) -or !(Test-Path -LiteralPath $InnoCompiler)) {
    throw "Inno Setup compiler not found. Pass -InnoCompiler with the full path to ISCC.exe."
}

if (!(Test-Path -LiteralPath $ScriptPath)) {
    throw "Inno script not found: $ScriptPath"
}

$scriptFullPath = (Resolve-Path -LiteralPath $ScriptPath).Path

Write-Host "Inno compiler: $InnoCompiler"
Write-Host "Inno script  : $scriptFullPath"

& $InnoCompiler $scriptFullPath

if ($LASTEXITCODE -ne 0) {
    throw "Inno Setup build failed with exit code $LASTEXITCODE"
}

Write-Host "Inno Setup package created successfully."
