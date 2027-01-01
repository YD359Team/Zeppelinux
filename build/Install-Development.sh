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
# Give the smoke test its own writable home and runtime directories. This also
# avoids baking first-run NuGet, PowerShell and .NET caches into the ISO.
tmp=$(mktemp -d)
cleanup() {
    dotnet build-server shutdown >/dev/null 2>&1 || :
    cd /
    rm -rf "$tmp"
}
trap cleanup EXIT
# Prevent build-server processes from retaining the bind-mounted /dev.
export DOTNET_CLI_USE_MSBUILD_SERVER=0
export MSBUILDDISABLENODEREUSE=1
export UseSharedCompilation=false
export HOME="$tmp/home"
export DOTNET_CLI_HOME="$HOME"
export XDG_RUNTIME_DIR="$tmp/runtime"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export NUGET_PACKAGES="$tmp/packages"
mkdir -p "$HOME" "$XDG_RUNTIME_DIR" "$NUGET_PACKAGES" "$tmp/project" "$tmp/file"
chmod 700 "$XDG_RUNTIME_DIR"
cd "$tmp"
pwsh -NoLogo -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()'
dotnet --list-sdks | grep '^10\.0\.'
printf '%s\n' '{"sdk":{"version":"10.0.100","rollForward":"latestFeature"}}' > global.json
# All reference packs are already installed. No external feed is needed.
cat > NuGet.Config <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <packageSources><clear /></packageSources>
</configuration>
EOF
cd "$tmp/project"
dotnet new console --framework net10.0 --no-restore
dotnet restore --configfile "$tmp/NuGet.Config" -p:NuGetAudit=false
dotnet build --no-restore
dotnet run --no-build --no-restore
cd "$tmp/file"
# Ubuntu's current AOT feed is missing runtime.linux-x64.Microsoft.DotNet.ILCompiler.
# Verify the managed file-based scripting path offline; keep default AOT in the acceptance checklist.
printf '%s\n' '#:property PublishAot=false' 'Console.WriteLine("Zeppelinux");' > smoke.cs
dotnet run --file smoke.cs
printf '%s\n' 'Installed AOT library packs (diagnostic):'
dpkg-query -L dotnet-sdk-aot-10.0 | grep -Ei 'ILCompiler|library-packs|NativeAOT' || :
