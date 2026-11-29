[CmdletBinding()]
Param(
    [Parameter()][switch]$SkipBuild,
    [Parameter()][switch]$Zip
)

. "$PSScriptRoot/lib/workspace.ps1"

$ErrorActionPreference = 'Stop'

ParseZedWorkspace

# The `ring` crate compiles assembly with clang, which the Visual Studio build
# tools don't put on the PATH.
if (-not (Get-Command clang -ErrorAction SilentlyContinue)) {
    $llvmBin = "C:\Program Files\LLVM\bin"
    if (Test-Path "$llvmBin\clang.exe") {
        $env:Path = "$llvmBin;$env:Path"
    }
    else {
        Write-Warning "clang was not found on the PATH; the ring crate needs it to build."
    }
}

$version = $env:RELEASE_VERSION
$channel = (Get-Content "$env:ZED_WORKSPACE\crates\zed\RELEASE_CHANNEL").Trim()
$arch = switch ($env:PROCESSOR_ARCHITECTURE) {
    "ARM64" { "aarch64" }
    "AMD64" { "x86_64" }
    default { $env:PROCESSOR_ARCHITECTURE.ToLower() }
}
$binDir = "$env:ZED_WORKSPACE\target\release"
$bundleDir = "$env:ZED_WORKSPACE\target\delta-$version-windows-$arch"

if (-not $SkipBuild) {
    Write-Output "Building Delta $version ($channel)"
    cargo build --release --package zed --package cli
    if ($LASTEXITCODE -ne 0) {
        throw "cargo build failed with exit code $LASTEXITCODE"
    }
}

if (Test-Path $bundleDir) {
    Remove-Item -Path $bundleDir -Recurse -Force
}
New-Item -Path "$bundleDir\bin" -ItemType Directory -Force | Out-Null

# The editor.
Copy-Item -Path "$binDir\delta.exe" -Destination "$bundleDir\delta.exe" -Force
# The CLI, named after the app so that `delta` on the PATH opens the editor.
Copy-Item -Path "$binDir\cli.exe" -Destination "$bundleDir\bin\delta.exe" -Force

if ($Zip) {
    $zipPath = "$env:ZED_WORKSPACE\target\delta-$version-windows-$arch.zip"
    Compress-Archive -Path "$bundleDir\*" -DestinationPath $zipPath -Force
    Write-Output "Wrote $zipPath"
}

Write-Output "Wrote $bundleDir"
