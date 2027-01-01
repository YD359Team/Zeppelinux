# Zeppelinux 0.1.0 acceptance

An ISO artifact is experimental until these checks pass. Record ISO SHA256, commit, VirtualBox version, firmware mode and result for each run.

## Boot and installation
- Boot a fresh Ubuntu 64-bit VM with VMSVGA, 4 vCPU, 8 GiB RAM and 64 GiB VDI.
- Test BIOS and EFI separately. Start with 3D acceleration disabled.
- Boot live desktop and launch installer. Disconnect network before installation to verify offline provisioning.
- Install to the virtual disk, remove ISO, reboot twice.
- Confirm desktop login and that no live-session or build-host identity persists.

## Installed system
Run as the normal desktop user:
```powershell
Get-Content /etc/zeppelinux-release
dotnet --list-sdks
pwsh -NoProfile -File /usr/share/zeppelinux/Test-Environment.ps1
git --version
gcc --version
```
The SDK smoke test must pass with networking disabled. Verify PowerShell is registered in /etc/shells and can be selected without replacing /bin/sh. Verify sudo, DNS and APT after reconnecting network. Verify no temporary build directories, host resolver settings or credentials remain.

## Optional IDE
With networking enabled, run Install-IDE.ps1 as the desktop user. Test decline, install, rerun and launch. Verify extensions are installed for the desktop user rather than root.

## Release gate
Record all failures. Do not publish a stable release before clean installation and offline SDK smoke tests pass. A successful CI build alone is insufficient.
