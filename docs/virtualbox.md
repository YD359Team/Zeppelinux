# Install and test Zeppelinux in VirtualBox

Status: experimental. A successful CI build produces an ISO candidate, not a validated release. The offline installation checks in [acceptance-0.1.0.md](acceptance-0.1.0.md) must still pass.

## 1. Download and verify the image

The first successful experimental image is [build 11](https://github.com/YD359Team/Zeppelinux/actions/runs/53174623704), commit `99ac78cd111aae5a845383d8b93ef75ccea99fe5`. [Download the artifact](https://github.com/YD359Team/Zeppelinux/actions/runs/53174623704/artifacts/18416068612) (5.42 GB ZIP, expires January 8, 2027). Both image build and SDK smoke CI passed. Actual VM boot and installation remain unverified.

Open [Build experimental ISO](https://github.com/YD359Team/Zeppelinux/actions/workflows/build-iso.yml) and select a successful run on `DEV_0.1.0`. Download the artifact named `Zeppelinux-0.1.0-experimental-amd64` from the run's Artifacts section while it is available (retention: 7 days). GitHub may require you to sign in.

Extract the ZIP archive; it contains `Zeppelinux-0.1.0-amd64.iso` and `SHA256SUMS`. Do not mount the ZIP itself. In PowerShell, from the extracted directory:

```powershell
$expected = (Get-Content ./SHA256SUMS -Raw).Trim() -split '\s+' | Select-Object -First 1
$actual = (Get-FileHash ./Zeppelinux-0.1.0-amd64.iso -Algorithm SHA256).Hash
if ($actual -ne $expected) { throw 'ISO checksum mismatch' }
```

Record the run, commit and hash with test results.

## 2. Create and boot a VM

- Name: Zeppelinux; type: Linux; version: Ubuntu (64-bit).
- Select the extracted ISO and skip unattended installation.
- Recommended: 4 vCPUs, 8 GB RAM, 64 GB dynamically allocated VDI.
- Display: VMSVGA, 128 MB video memory; leave 3D acceleration disabled initially.
- Network: NAT; disconnect the virtual cable for the offline acceptance test.
- Test default BIOS first and repeat with EFI enabled in a separate clean VM.

Boot into the live desktop and launch its installer. Select **only the new virtual disk** for installation. Create a user and complete installation. Remove the ISO after shutdown/reboot, then boot from the virtual disk and sign in.

## 3. Verify offline development

With the network still disconnected, open a terminal as the installed desktop user:

```sh
dotnet --list-sdks
pwsh -NoProfile -File /usr/share/zeppelinux/Test-Environment.ps1
git --version
gcc --version
```

The SDK list must include 10.0. PowerShell must run as a normal user, and the smoke test must create, build and run a .NET 10 console project and a standalone C# file. If any step fails, record its output; a passing live-session check is not a substitute for checking the installed OS.

## 4. Optional VS Code installation

Reconnect the virtual network cable. To install VS Code using the official Snap Store after reviewing the prompt:

```sh
pwsh -File /usr/share/zeppelinux/Install-IDE.ps1
```

For an intentional unattended installation (sudo may still require authentication):

```sh
pwsh -File /usr/share/zeppelinux/Install-IDE.ps1 -Silent
```

The IDE and Marketplace extensions are optional online downloads. The .NET SDK itself must work without them or an internet connection.

Guest Additions and shared folders are optional. Take a snapshot before experimenting. Installation, offline SDK availability and graphical behavior must be validated before release.
