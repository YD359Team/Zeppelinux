# IDE provisioning

Approved design: do not redistribute Visual Studio Code or proprietary extensions in the ISO. Offer installation from Microsoft's official distribution channel in the OS installer or first-login Welcome application.

## Proposed interface

`Install-IDE.ps1 -Silent` — explicit opt-in to unattended provisioning; never bypass license requirements. Without the switch, show the package source, extensions and confirmation. The installer may persist the user's opt-in for first login. Install extensions under the actual desktop user's identity, never root. Do not silently accept third-party extension terms. C# Dev Kit is optional and its licensing must be disclosed.

## Requirements

- Use official signed package distribution; verify repository trust and package origin.
- Handle offline operation, cancellation, retry and already-installed packages.
- Keep SDK, PowerShell and CLI development functional without IDE or network.
- Report IDE readiness only after installation and extension checks succeed.
- Never execute untrusted downloaded scripts or grant broad passwordless sudo.

Implementation and license validation pending. Offline ISO does not guarantee VS Code availability; internet access is required for initial IDE provisioning unless the user supplies an authorized local installer.
