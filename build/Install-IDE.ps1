#Requires -Version 7.4
[CmdletBinding()]
param([switch]$Silent,[switch]$CSharpDevKit,[switch]$SkipExtensions)
$ErrorActionPreference = 'Stop'
if ((& id -u) -eq '0') { throw 'Run as the desktop user, not root.' }
function Invoke-Checked {
    param([string]$Command,[string[]]$Arguments)
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Command failed: $LASTEXITCODE" }
}
if (-not $Silent) {
    Write-Host 'Install Microsoft Visual Studio Code from the official Snap Store.'
    Write-Host 'VS Code and extensions have separate license terms: https://code.visualstudio.com/license'
    if ((Read-Host 'Continue? [y/N]') -notmatch '^(y|yes)$') { return }
}
if (-not (Get-Command code -ErrorAction SilentlyContinue)) {
    if (-not (Get-Command snap -ErrorAction SilentlyContinue)) { throw 'snapd is required for this installation method.' }
    Invoke-Checked sudo @('snap','install','code','--classic')
}
$code = Get-Command code -ErrorAction SilentlyContinue
if (-not $code -and (Test-Path /snap/bin/code)) { $code = '/snap/bin/code' }
if (-not $code) { throw 'VS Code executable not found' }
if (-not $SkipExtensions) {
    $extensions = @('ms-dotnettools.csharp','ms-vscode.PowerShell')
    if ($CSharpDevKit) { $extensions += 'ms-dotnettools.csdevkit' }
    foreach ($extension in $extensions) {
        Invoke-Checked $code.ToString() @('--install-extension',$extension)
    }
}
Invoke-Checked $code.ToString() @('--version')
