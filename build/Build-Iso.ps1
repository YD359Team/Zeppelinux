#Requires -Version 7.4
[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$Iso,
 [Parameter(Mandatory)][ValidatePattern('^[a-fA-F0-9]{64}$')][string]$Sha256,
 [Parameter(Mandatory)][string]$Output,
 [Parameter(Mandatory)][string]$MicrosoftBootstrap,
 [Parameter(Mandatory)][ValidatePattern('^[a-fA-F0-9]{64}$')][string]$MicrosoftSha256
)
$ErrorActionPreference = 'Stop'
if ((& id -u) -ne '0') { throw 'Run in an isolated Linux build VM as root' }
function Run([string]$Command,[string[]]$Arguments) {
 & $Command @Arguments
 if ($LASTEXITCODE -ne 0) { throw "$Command failed: $LASTEXITCODE" }
}
$isoPath = (Resolve-Path $Iso).Path
$outPath = [IO.Path]::GetFullPath($Output)
if (Test-Path $outPath) { throw 'Output already exists' }
if ((Get-FileHash $isoPath).Hash -ne $Sha256) { throw 'ISO checksum mismatch' }
$repo = Split-Path $PSScriptRoot -Parent
$work = Join-Path ([IO.Path]::GetTempPath()) ("zeppelinux-" + [guid]::NewGuid())
New-Item -ItemType Directory $work | Out-Null
$root = Join-Path $work root
$mounted = @()
try {
 $sq = Join-Path $work original.squashfs
 Run xorriso @('-osirrox','on','-indev',$isoPath,'-extract','/casper/filesystem.squashfs',$sq)
 Run unsquashfs @('-d',$root,$sq)
 Remove-Item -LiteralPath $sq -Force
 $stage = Join-Path $root opt/zeppelinux-build
 New-Item -ItemType Directory -Force $stage | Out-Null
 Copy-Item (Join-Path $repo build) $stage -Recurse
 Copy-Item (Join-Path $repo config) $stage -Recurse
 Copy-Item $MicrosoftBootstrap (Join-Path $stage microsoft.deb)
 foreach ($fs in @('dev','dev/pts','proc','sys')) {
   $target = Join-Path $root $fs
   Run mount @('--bind',"/$fs",$target)
   $mounted += $target
 }
 # Preserve the live image resolver and APT configuration during provisioning.
 $resolver = Join-Path $root etc/resolv.conf
 $resolverBackup = Join-Path $work resolv.conf.original
 Run cp @('-a','--',$resolver,$resolverBackup)
 Run rm @('-f','--',$resolver)
 Run cp @('-L','--','/etc/resolv.conf',$resolver)
 $apt = Join-Path $root etc/apt
 $aptBackup = Join-Path $work apt-original
 Run cp @('-a','--',$apt,$aptBackup)
 # Use only signed online Ubuntu sources during the build; the live CD is not mounted.
 Run rm @('-f','--',(Join-Path $apt sources.list))
 Run rm @('-rf','--',(Join-Path $apt sources.list.d))
 New-Item -ItemType Directory (Join-Path $apt sources.list.d) | Out-Null
 @'
Types: deb
URIs: https://archive.ubuntu.com/ubuntu
Suites: resolute resolute-updates
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: https://security.ubuntu.com/ubuntu
Suites: resolute-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
'@ | Set-Content (Join-Path $apt sources.list.d/ubuntu.sources)
 Run chroot @($root,'getent','hosts','archive.ubuntu.com')
 $policy = Join-Path $root usr/sbin/policy-rc.d
 if (Test-Path $policy) { throw 'Unexpected existing service policy' }
 "#!/bin/sh`nexit 101" | Set-Content $policy
 Run chmod @('755',$policy)
 Run chroot @($root,'/bin/sh','/opt/zeppelinux-build/build/Bootstrap-PowerShell.sh','/opt/zeppelinux-build/microsoft.deb',$MicrosoftSha256)
 # Diagnose native command discovery before running provisioning.
 Run chroot @($root,'/usr/bin/id','-u')
 Run chroot @($root,'/usr/bin/env','-i','HOME=/root','PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin','TERM=dumb','LANG=C.UTF-8','/bin/sh','-c','cd /opt/zeppelinux-build && exec "$@"','zeppelinux','/usr/bin/pwsh','-NoLogo','-NoProfile','-NonInteractive','-Command','try { & /usr/bin/id -u; & id -u } catch { [Console]::Error.WriteLine($_.Exception.ToString()); [Console]::Error.WriteLine($_.ScriptStackTrace); exit 1 }')
 Run chroot @($root,'/usr/bin/env','-i','HOME=/root','PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin','TERM=dumb','LANG=C.UTF-8','DEBIAN_FRONTEND=noninteractive','/bin/sh','-c','cd /opt/zeppelinux-build && exec "$@"','zeppelinux','/usr/bin/pwsh','-NoLogo','-NoProfile','-NonInteractive','-Command','Set-Location -LiteralPath /opt/zeppelinux-build; try { & /opt/zeppelinux-build/build/Install-Development.ps1 } catch { [Console]::Error.WriteLine($_.Exception.ToString()); [Console]::Error.WriteLine($_.ScriptStackTrace); exit 1 }')
 Run chroot @($root,'/usr/bin/env','-i','HOME=/root','PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin','TERM=dumb','LANG=C.UTF-8','/bin/sh','-c','cd /opt/zeppelinux-build && exec "$@"','zeppelinux','/usr/bin/pwsh','-NoLogo','-NoProfile','-NonInteractive','-Command','Set-Location -LiteralPath /opt/zeppelinux-build; try { & /opt/zeppelinux-build/build/Register-PowerShell.ps1 } catch { [Console]::Error.WriteLine($_.Exception.ToString()); exit 1 }')
 Remove-Item $policy
 Run rm @('-f','--',$resolver)
 Run cp @('-a','--',$resolverBackup,$resolver)
 # Restore installer-specific sources, retaining the new Microsoft source and pin.
 Run rm @('-f','--',(Join-Path $apt sources.list.d/ubuntu.sources))
 if (Test-Path (Join-Path $aptBackup sources.list)) {
   Run cp @('-a','--',(Join-Path $aptBackup sources.list),(Join-Path $apt sources.list))
 }
 if (Test-Path (Join-Path $aptBackup sources.list.d)) {
   Run cp @('-a','--',((Join-Path $aptBackup sources.list.d) + '/.'),(Join-Path $apt sources.list.d))
 }
 $dest = Join-Path $root usr/share/zeppelinux
 New-Item -ItemType Directory -Force $dest | Out-Null
 foreach ($name in @('Install-IDE.ps1','Set-UserShell.ps1','Test-Environment.ps1')) { Copy-Item (Join-Path $PSScriptRoot $name) $dest }
 Copy-Item (Join-Path $repo config/filesystem/etc/zeppelinux-release) (Join-Path $root etc/zeppelinux-release)
 Run chroot @($root,'apt-get','clean')
 Remove-Item $stage -Recurse -Force
 for ($i=$mounted.Count-1;$i -ge 0;$i--) { Run umount @($mounted[$i]) }
 $mounted = @()
 $newSq = Join-Path $work filesystem.squashfs
 Run mksquashfs @($root,$newSq,'-comp','xz','-b','131072','-noappend')
 $manifest = Join-Path $work filesystem.manifest
 $lines = & chroot $root dpkg-query -W '-f=${Package} ${Version}\n'
 if ($LASTEXITCODE -ne 0) { throw 'Manifest generation failed' }
 $lines | Set-Content $manifest
 $size = Join-Path $work filesystem.size
 $du = & du -sx --block-size=1 $root
 $bytes = ($du -split '\s+')[0]
 if ($LASTEXITCODE -ne 0) { throw 'Size calculation failed' }
 $bytes | Set-Content $size
 Run xorriso @('-indev',$isoPath,'-outdev',$outPath,'-boot_image','any','replay','-map',$newSq,'/casper/filesystem.squashfs','-map',$manifest,'/casper/filesystem.manifest','-map',$size,'/casper/filesystem.size','-volid','Zeppelinux 0.1.0 DEV','-commit')
 Get-FileHash $outPath -Algorithm SHA256
} finally {
 for ($i=$mounted.Count-1;$i -ge 0;$i--) { & umount $mounted[$i] }
 if ($mounted | Where-Object { & mountpoint -q $_; $LASTEXITCODE -eq 0 }) { Write-Warning "Mounted filesystems remain; inspect $work" }
 else { Run rm @('-rf','--one-file-system','--',$work) }
}
