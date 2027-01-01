#!/bin/sh
set -eu
[ "$(id -u)" = 0 ] || exit 1
. /etc/os-release
[ "$ID" = ubuntu ] && [ "$VERSION_ID" = 26.04 ] || exit 1
cd /opt/zeppelinux-build
export DEBIAN_FRONTEND=noninteractive
export DOTNET_CLI_TELEMETRY_OPTOUT=1
export DOTNET_NOLOGO=1
set --
for list in config/packages/base.txt config/packages/dotnet.txt; do
    while IFS= read -r package || [ -n "$package" ]; do
        case "$package" in ''|\#*) continue;; esac
        printf '%s\n' "$package" | grep -Eq '^[a-z0-9][a-z0-9+.-]*$' || exit 1
        set -- "$@" "$package"
    done < "$list"
done
apt-get update
apt-get install -y "$@" snapd
shell=$(command -v pwsh)
grep -Fxq "$shell" /etc/shells || printf '%s\n' "$shell" >> /etc/shells
pwsh -NoLogo -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()'
dotnet --list-sdks | grep '^10\.0\.'
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
printf '%s\n' '{"sdk":{"version":"10.0.100","rollForward":"latestFeature"}}' > global.json
dotnet new console --framework net10.0 --no-restore
dotnet restore --source "$tmp" -p:NuGetAudit=false
dotnet build --no-restore
dotnet run --no-build --no-restore
printf '%s\n' 'Console.WriteLine("Zeppelinux");' > smoke.cs
dotnet run --file smoke.cs
