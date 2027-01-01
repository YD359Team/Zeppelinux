#Requires -Version 7.4
param([switch]$Silent)
$ErrorActionPreference = 'Stop'
if ((& id -u) -eq '0') { throw 'Run as the intended desktop user.' }
$pwsh = (Get-Command pwsh -CommandType Application).Source
if ($pwsh -notin (Get-Content /etc/shells)) { throw 'PowerShell must be registered in /etc/shells by the system installer.' }
if (-not $Silent -and (Read-Host 'Set PowerShell as your login shell? [y/N]') -notmatch '^(y|yes)$') { return }
& chsh -s $pwsh
if ($LASTEXITCODE -ne 0) { throw 'chsh failed' }
