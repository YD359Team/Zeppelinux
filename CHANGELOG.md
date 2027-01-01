# Changelog

## 0.1.0 (unreleased)

- Establish distribution configuration and development environment provisioning.
- Add initial SDK smoke tests and CI validation.

- Add opt-in VS Code provisioning via Snap and user-level extensions.
- Add PowerShell registration and user login shell configuration.
- Add distribution release metadata.
- Add upstream ISO checksum and filesystem inspection workflow.
- Isolate chroot provisioning from the CI runner environment and use disposable SDK smoke-test directories.
- Validate console project and managed file-based C# execution with no external NuGet feed.
- Record the missing Ubuntu Native AOT pack as a separate validation gap, and stop SDK build servers before unmounting the image.
- Rebuild experimental ISO when any build or configuration file changes.
