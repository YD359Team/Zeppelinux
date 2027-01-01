#Requires -Version 7.4
# Run as root inside a disposable Ubuntu 26.04 build root.
$ErrorActionPreference = 'Stop'
if ((& id -u) -ne '0') { throw 'Root privileges required' }
if ((Get-Content /etc/os-release -Raw) -notmatch '(?m)^VERSION_ID="?26\.04"?$') { throw 'Ubuntu 26.04 required' }
$root = Split-Path $PSScriptRoot -Parent
$packages = @('base','dotnet') | ForEach-Object {
    Get-Content (Join-Path $root "config/packages/$_.txt") | Where-Object { $_ -match '^[a-z0-9][a-z0-9+.-]*$' }
}
$env:DEBIAN_FRONTEND = 'noninteractive'
& apt-get update
if ($LASTEXITCODE -ne 0) { throw 'APT update failed' }
& apt-get install -y @packages
if ($LASTEXITCODE -ne 0) { throw 'APT install failed' }
& (Join-Path $PSScriptRoot 'Test-Environment.ps1')
