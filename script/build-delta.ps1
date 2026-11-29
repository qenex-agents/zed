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
# The architecture of the binaries, taken from the Rust target the toolchain
# builds for. PROCESSOR_ARCHITECTURE is not reliable here: an x64 PowerShell
# on ARM64 Windows reports the emulated architecture.
$hostTriple = (rustc -vV | Select-String -Pattern '^host: (.+)$').Matches[0].Groups[1].Value
$arch = switch -Regex ($hostTriple) {
    "aarch64" { "aarch64" }
    "x86_64" { "x86_64" }
    default { ($hostTriple -split "-")[0] }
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
