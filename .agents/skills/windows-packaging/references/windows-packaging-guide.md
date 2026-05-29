# Windows Packaging End-to-End Guide

Use this guide when creating a complete Windows packaging plan or package folder.

## Discovery Checklist

Collect or infer:

- App name, executable name, version, publisher, icon, and AppId.
- Build output directory and target deployment directory.
- CMake generator, compiler family, architecture, and build type.
- Qt version, Qt bin path, required modules, QML import paths, WebEngine usage, SQL drivers, network/TLS usage, image/icon formats, translations, and styles.
- Third-party runtime roots such as FFmpeg, OpenCV, OpenSSL, libusb, or vendor SDKs.
- Resource/config directories needed at runtime.
- Installer, portable ZIP, auto-start, service, signing, and clean-machine verification requirements.

## Recommended Build Flow

1. Build Release binaries.
2. Create or clean a project-local deploy directory such as `package/windows/app`.
3. Copy the app executable and required non-Qt resources.
4. Run `scripts/copy_qt_deps.ps1` to invoke `windeployqt`.
5. Run `scripts/copy_runtime_deps.ps1` for explicit third-party DLLs and resources.
6. Run `scripts/check_dependencies.ps1` with feature flags that match the app.
7. Build portable ZIP with `scripts/package_zip.ps1` when requested.
8. Build the installer with `scripts/package_inno.ps1` when requested.
9. Verify install, launch, uninstall, reinstall, and clean-machine startup.

## Directory Contract

Prefer one app root where the executable, Qt DLLs, plugins, and runtime resources live together. Inno Setup can then copy `app/*` recursively, and ZIP packaging can archive the same validated folder.

Keep generated outputs outside the app root:

```text
package/windows/app      # validated runtime tree
package/windows/scripts  # package helper scripts
package/windows/installer
package/windows/output
```

## Decision Rules

- Use Inno Setup when shortcuts, registry tasks, uninstall cleanup, or polished installer behavior matter.
- Use CPack ZIP when a simple portable package is enough.
- Use CPack NSIS only when the project intentionally wants packaging to remain inside CMake.
- Use `windeployqt` as the first pass for Qt dependencies, then add explicit copies for non-Qt DLLs.
- Add service scripts only for a service executable, not for a GUI application.
- Add auto-start only as an optional installer task unless product requirements say otherwise.

## Clean-Machine Acceptance

A package is not release-ready until it is tested on a machine or VM without the developer toolchain installed. Verify:

- App starts from Explorer and from `cmd`.
- Required Qt plugin folders exist.
- HTTPS, SQL, WebEngine, multimedia, and images work if used.
- No Debug DLLs or PDB-only debug artifacts are in the release package unless requested.
- Installer installs, launches, uninstalls, and reinstalls cleanly.
- Auto-start does not launch twice.
- Config/log writes do not require Program Files write access unless portable mode is explicit.
