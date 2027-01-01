# Package source policy

Use Ubuntu packages for .NET SDK and native dependencies. Restrict Microsoft's APT feed to PowerShell using package pinning. Bootstrap PowerShell using POSIX shell before invoking PowerShell-based provisioning. Verify the Microsoft repository bootstrap package against a trusted checksum supplied by the build operator. No unverified download fallback. If PowerShell is unavailable from the Ubuntu 26.04 Microsoft feed, fail the build and investigate rather than silently mixing distribution releases.

Reference: https://learn.microsoft.com/en-us/powershell/scripting/install/install-ubuntu
