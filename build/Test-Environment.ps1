#Requires -Version 7.4
$ErrorActionPreference = 'Stop'
function Invoke-Checked {
    param([string]$Command, [string[]]$Arguments)
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Command failed: $LASTEXITCODE" }
}
$sdks = & dotnet --list-sdks
if ($LASTEXITCODE -ne 0 -or -not ($sdks -match '^10\.0\.')) { throw '.NET 10 SDK missing' }
$dir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $dir | Out-Null
Push-Location $dir
try {
    '{"sdk":{"version":"10.0.100","rollForward":"latestFeature"}}' | Set-Content global.json
    @'
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <packageSources><clear /></packageSources>
</configuration>
'@ | Set-Content NuGet.Config
    New-Item -ItemType Directory project,file | Out-Null
    Set-Location project
    Invoke-Checked dotnet @('new','console','--framework','net10.0','--no-restore')
    Invoke-Checked dotnet @('restore','--configfile',(Join-Path $dir NuGet.Config),'-p:NuGetAudit=false')
    Invoke-Checked dotnet @('build','--no-restore')
    Invoke-Checked dotnet @('run','--no-build','--no-restore')
    Set-Location (Join-Path $dir file)
    # Managed file-based applications must work without any external packages.
    '#:property PublishAot=false','Console.WriteLine("Zeppelinux");' | Set-Content smoke.cs
    Invoke-Checked dotnet @('run','--file','smoke.cs')
} finally {
    Pop-Location
    Remove-Item -LiteralPath $dir -Recurse -Force
}
