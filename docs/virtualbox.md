# Install Zeppelinux in VirtualBox

Status: planned installation procedure; no validated Zeppelinux ISO is available yet.

1. Download the ISO and SHA256 from the project's release or experimental CI artifact when available. Verify with `Get-FileHash .\\Zeppelinux.iso -Algorithm SHA256` on Windows.
2. Create a VM named Zeppelinux, Linux / Ubuntu (64-bit). Select the ISO and skip unattended installation.
3. Recommended: 4 vCPUs, 8 GB RAM, 64 GB dynamically allocated VDI, VMSVGA graphics with 128 MB video memory, NAT networking. Start with 3D acceleration disabled; EFI may be enabled for UEFI testing.
4. Boot the ISO, launch the graphical installer, select the virtual disk only, create a user, and complete installation. Remove the ISO after shutdown/reboot.
5. In a terminal run `dotnet --info`, `pwsh`, then `dotnet new console -o ~/hello-zl` and `dotnet run --project ~/hello-zl`.
6. With networking enabled, run `pwsh -File /usr/share/zeppelinux/Install-IDE.ps1` if VS Code is desired.

Guest Additions and shared folders are optional. Take a snapshot before experimenting. Installation, offline SDK availability and graphical behavior must be validated before release.
