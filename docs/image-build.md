# Image build plan

Use a verified Ubuntu/Kubuntu 26.04 amd64 live ISO as the installer base. Preserve its boot and installer metadata; inspect the actual squashfs layout before implementing remastering. Build in an isolated Linux runner. Stage SDK, PowerShell and dependencies into the installed filesystem, not merely the live session. Register pwsh in /etc/shells without replacing /bin/sh. Include snapd for opt-in IDE provisioning. Test installation with network disabled and check the installed user session. No bootable image has been produced yet.
