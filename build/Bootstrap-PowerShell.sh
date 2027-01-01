#!/bin/sh
set -eu
[ "$(id -u)" = 0 ] || { echo 'Root required' >&2; exit 1; }
. /etc/os-release
[ "$ID" = ubuntu ] && [ "$VERSION_ID" = 26.04 ] || { echo 'Ubuntu 26.04 required' >&2; exit 1; }
# The caller supplies a trusted, independently verified Microsoft repository bootstrap.
[ "$#" = 2 ] || { echo 'Usage: sh Bootstrap-PowerShell.sh package.deb sha256' >&2; exit 1; }
printf '%s  %s\n' "$2" "$1" | sha256sum -c -
dpkg -i "$1"
# Restrict Microsoft feed to PowerShell; avoid mixing .NET packages.
cat > /etc/apt/preferences.d/zeppelinux-microsoft <<'EOF'
Package: powershell
Pin: origin packages.microsoft.com
Pin-Priority: 500

Package: *
Pin: origin packages.microsoft.com
Pin-Priority: -1
EOF
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y powershell
pwsh -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()'
