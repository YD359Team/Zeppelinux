#Requires -Version 7.4
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Iso,[Parameter(Mandatory)][ValidatePattern('^[a-fA-F0-9]{64}$')][string]$Sha256,[Parameter(Mandatory)][string]$Output)
$ErrorActionPreference = 'Stop'
$isoPath = (Resolve-Path -LiteralPath $Iso).Path
if ((Get-FileHash -LiteralPath $isoPath -Algorithm SHA256).Hash -ne $Sha256) { throw 'ISO checksum mismatch' }
if (Test-Path -LiteralPath $Output) { throw 'Output must not exist' }
New-Item -ItemType Directory -Path $Output | Out-Null
$outPath = (Resolve-Path -LiteralPath $Output).Path
function Invoke-Xorriso {
    param([string[]]$Arguments)
    & xorriso @Arguments
    if ($LASTEXITCODE -ne 0) { throw "xorriso failed: $LASTEXITCODE" }
}
Invoke-Xorriso @('-indev',$isoPath,'-report_el_torito','plain') 2>&1 | Out-File (Join-Path $outPath 'boot.txt')
Invoke-Xorriso @('-osirrox','on','-indev',$isoPath,'-extract','/casper',(Join-Path $outPath 'casper'))
Get-ChildItem (Join-Path $outPath 'casper') -Recurse -File | Select-Object Name,Length,FullName | ConvertTo-Json | Set-Content (Join-Path $outPath 'layout.json')
Get-ChildItem (Join-Path $outPath 'casper') -Filter '*.squashfs' -Recurse | ForEach-Object {
    & unsquashfs -s $_.FullName
    if ($LASTEXITCODE -ne 0) { throw "Invalid squashfs: $_" }
}
