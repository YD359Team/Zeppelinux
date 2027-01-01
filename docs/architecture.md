# Architecture

Target: Ubuntu 26.04 LTS, amd64, KDE Plasma, systemd, APT. .NET 10 LTS is mandatory; .NET 11 is optional until its package source is verified. PowerShell is the interactive shell; POSIX shell remains the system shell. VS Code redistribution and extension licensing must be resolved before public ISO publication.

Image pipeline: verified upstream ISO -> offline package staging -> filesystem customization -> installer integration -> bootable ISO -> QEMU installation and smoke tests. Preserve upstream boot metadata and validate UEFI and BIOS independently. Do not claim offline readiness until the installed image passes tests with networking disabled.
