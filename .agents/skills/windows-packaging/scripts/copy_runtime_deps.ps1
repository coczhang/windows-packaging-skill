param(
    [Parameter(Mandatory=$true)]
    [string]$DeployDir,

    [string]$ThirdPartyDir,

    [string[]]$DllSourceDirs = @(),

    [string[]]$ResourceSourceDirs = @(),

    [switch]$IncludePdb
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (!(Test-Path -LiteralPath $DeployDir)) {
    throw "DeployDir not found: $DeployDir"
}

$deployPath = (Resolve-Path -LiteralPath $DeployDir).Path

function Copy-FilesByPattern {
    param(
        [Parameter(Mandatory=$true)][string]$SourceDir,
        [Parameter(Mandatory=$true)][string]$TargetDir,
        [Parameter(Mandatory=$true)][string[]]$Patterns
    )

    if (!(Test-Path -LiteralPath $SourceDir)) {
        Write-Warning "Directory not found: $SourceDir"
        return
    }

    $sourcePath = (Resolve-Path -LiteralPath $SourceDir).Path

    foreach ($pattern in $Patterns) {
        $matches = Get-ChildItem -Path (Join-Path $sourcePath $pattern) -File -ErrorAction SilentlyContinue
        foreach ($item in $matches) {
            Write-Host "Copying $($item.Name)"
            Copy-Item -LiteralPath $item.FullName -Destination $TargetDir -Force
        }
    }
}

function Copy-DirectoryIfExists {
    param(
        [Parameter(Mandatory=$true)][string]$SourceDir,
        [Parameter(Mandatory=$true)][string]$TargetDir
    )

    if (!(Test-Path -LiteralPath $SourceDir)) {
        Write-Warning "Directory not found: $SourceDir"
        return
    }

    $name = Split-Path -Leaf $SourceDir
    $destination = Join-Path $TargetDir $name
    Write-Host "Copying directory $SourceDir -> $destination"
    Copy-Item -LiteralPath $SourceDir -Destination $destination -Recurse -Force
}

$patterns = @("*.dll", "*.json", "*.conf", "*.ini", "*.qss", "*.qm")

if ($IncludePdb) {
    $patterns += "*.pdb"
}

if (![string]::IsNullOrWhiteSpace($ThirdPartyDir)) {
    $thirdPartyPath = $ThirdPartyDir
    $DllSourceDirs += @(
        (Join-Path $thirdPartyPath "ffmpeg\bin"),
        (Join-Path $thirdPartyPath "opencv\bin"),
        (Join-Path $thirdPartyPath "openssl\bin"),
        (Join-Path $thirdPartyPath "libusb\bin"),
        (Join-Path $thirdPartyPath "sdk\bin")
    )
}

foreach ($dir in $DllSourceDirs) {
    if (![string]::IsNullOrWhiteSpace($dir)) {
        Copy-FilesByPattern -SourceDir $dir -TargetDir $deployPath -Patterns $patterns
    }
}

foreach ($dir in $ResourceSourceDirs) {
    if (![string]::IsNullOrWhiteSpace($dir)) {
        Copy-DirectoryIfExists -SourceDir $dir -TargetDir $deployPath
    }
}

Write-Host "Runtime dependency copy completed: $deployPath"
