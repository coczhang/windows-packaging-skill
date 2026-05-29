# Windows Packaging Troubleshooting Guide

Use this guide for startup failures, missing DLLs, plugin errors, and clean-machine validation.

## First Pass

1. Run the executable from `cmd` inside the deployed app directory.
2. Confirm the same build works on a clean Windows VM without Qt, Visual Studio, or third-party SDKs installed.
3. Run `scripts/check_dependencies.ps1` against the deploy directory.
4. Inspect missing modules with a dependency tool when a native loader error appears.
5. Check Windows Defender, SmartScreen, Device Guard, controlled folder access, and antivirus quarantine logs.

## Symptom Matrix

| Symptom | Likely cause | Packaging fix |
| --- | --- | --- |
| Qt platform plugin error | Missing or mismatched `platforms/qwindows.dll` | Re-run `windeployqt`; verify Qt/compiler/build-type match |
| Works on developer machine only | DLL found through developer `PATH` or installed SDK | Copy third-party runtime DLLs explicitly and retest in clean VM |
| HTTPS fails | Missing OpenSSL DLLs or Qt TLS plugin | Copy OpenSSL runtime and/or Qt `tls` folder |
| SQLite fails | Missing `sqldrivers/qsqlite.dll` | Deploy `sqldrivers` or run `windeployqt` with SQL module present |
| WebEngine blank page | Missing resources/subprocess/locales | Re-run `windeployqt --webengine` |
| Images/icons missing | Missing `imageformats` plugins or resources | Deploy `imageformats` and app resource folders |
| Writes fail under Program Files | App writes to install directory | Use AppData via `QStandardPaths` or make portable mode explicit |
| Auto-start launches twice | Registry and Startup folder both enabled | Keep one startup mechanism |
| Upgrade fails replacing files | App still running | Add installer close-app behavior or stop services before install |

## Debug/Release Audit

Look for debug-only names in release packages:

- Qt DLLs ending in `d.dll`, such as `Qt6Cored.dll`.
- Debug plugin DLLs ending in `d.dll`.
- PDB files unless a symbol package is intended.

## Clean-Machine Checklist

- Launch from Explorer and `cmd`.
- Exercise networking/HTTPS, database, WebEngine, multimedia, image loading, and hardware/vendor SDK paths used by the app.
- Install, launch after install, uninstall, reinstall, and upgrade over a previous version.
- Verify desktop/start menu shortcuts and working directory.
- Verify auto-start task behavior if selected.
- Confirm logs/config are written to expected writable locations.
- Confirm signed artifacts show the expected publisher when signing is required.
