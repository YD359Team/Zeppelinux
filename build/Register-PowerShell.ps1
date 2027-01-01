#Requires -Version 7.4
$ErrorActionPreference = 'Stop'
if ((& id -u) -ne '0') { throw 'Root privileges required' }
$path = (Get-Command pwsh -CommandType Application).Source
if ($path -notmatch '^/[^\r\n]+$' -or -not (Test-Path -LiteralPath $path)) { throw 'Invalid PowerShell path' }
if ($path -notin (Get-Content /etc/shells)) { Add-Content -LiteralPath /etc/shells -Value $path }
Write-Host "Registered $path; system shell unchanged."
