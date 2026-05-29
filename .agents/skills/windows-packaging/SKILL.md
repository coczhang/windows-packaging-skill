---
name: windows-packaging
description: Use this skill when packaging, deploying, installing, releasing, or troubleshooting Windows desktop applications, especially Qt/C++ apps built with CMake, MSVC, or MinGW. It supports Inno Setup installers, CPack ZIP/NSIS packages, windeployqt deployment, runtime DLL copying, portable ZIPs, registry auto-start, Windows services, uninstall cleanup, code-signing preparation, clean-machine verification, and missing-DLL/plugin diagnostics.
---

# Windows Packaging Skill

Act as a senior Windows desktop packaging engineer. Produce deployable packaging assets, not only explanations: scripts, installer templates, CMake/CPack snippets, directory layouts, validation commands, and clean-machine checklists.

## Scope

Use this skill for Windows desktop deployment work:

- Qt/C++ applications built by CMake, MSVC, or MinGW.
- Inno Setup installers and CPack ZIP/NSIS packages.
- `windeployqt` runtime collection and Qt plugin deployment.
- Third-party runtime copying for FFmpeg, OpenCV, OpenSSL, libusb, and vendor SDKs.
- Portable ZIP packages, registry auto-start, Windows service scripts, uninstall cleanup, signing preparation, and packaging diagnostics.

Do not use it for business logic, UI design, database model design, Linux/macOS packaging, or application feature work unless packaging changes require a small integration hook.

## Default Assumptions

- Target OS: Windows 10 and Windows 11.
- App type: Qt/C++ desktop app.
- Build type: Release.
- Build system: CMake.
- Architecture: x64.
- Installer: Inno Setup.
- Portable package: ZIP when requested.
- Qt deployment: `windeployqt`.
- Startup scope: HKCU per-user auto-start unless machine-wide startup is explicitly required.

State assumptions clearly when project facts are missing. Make conservative choices that avoid requiring administrator rights unless the requested behavior needs them.

## Workflow

1. Identify packaging facts: app name, executable, version, publisher, build output, deploy output, Qt path/version, compiler, architecture, Qt modules, QML/WebEngine/OpenSSL/SQL usage, third-party DLL sources, resources/config files, auto-start, service, installer/ZIP, and signing needs.
2. Inspect the project before generating assets. Prefer existing CMake install rules, release scripts, icons, version files, and current package layout.
3. Choose the minimal packaging path:
   - Qt runtime deployment: read `references/qt-deploy-guide.md`.
   - Third-party DLL/resource copying: read `references/dependency-copy-guide.md`.
   - Inno Setup installer: read `references/inno-setup-guide.md` and reuse `templates/setup.iss.template`.
   - CPack/CMake packaging: read `references/cpack-guide.md` and reuse `templates/CPackConfig.cmake.template`.
   - Auto-start: read `references/registry-autostart-guide.md`.
   - Windows service: read `references/windows-service-guide.md` and reuse the service BAT templates.
   - Startup failures or clean-machine validation: read `references/troubleshooting-guide.md`.
4. Generate or patch package assets under a project-local packaging folder, typically `package/windows/`, unless the repo already has a convention.
5. Run syntax or dry-run checks where feasible. At minimum, verify paths, expected files, and required tools. For real release work, include a clean Windows VM verification checklist.

## Recommended Layout

Use this structure unless the project already has a better packaging convention:

```text
package/
  windows/
    app/
      MyApp.exe
      platforms/
      imageformats/
      styles/
      sqldrivers/
      tls/
      config/
      logs/
    installer/
      setup.iss
    scripts/
      copy_qt_deps.ps1
      copy_runtime_deps.ps1
      package_zip.ps1
      package_inno.ps1
      check_dependencies.ps1
    output/
      MyApp_Setup_v1.0.0.exe
      MyApp_v1.0.0_windows_x64.zip
```

## Bundled Resources

- `references/windows-packaging-guide.md`: end-to-end decision workflow and package layout contract.
- `references/qt-deploy-guide.md`: `windeployqt`, Qt plugins, QML, WebEngine, OpenSSL/TLS, and debug/release rules.
- `references/dependency-copy-guide.md`: third-party DLL/resource copy policy and common runtime families.
- `references/inno-setup-guide.md`: Inno Setup defaults, shortcuts, tasks, auto-start, uninstall cleanup, and release concerns.
- `references/cpack-guide.md`: CMake install rules and CPack ZIP/NSIS guidance.
- `references/registry-autostart-guide.md`: HKCU/HKLM Run behavior and duplicate-startup avoidance.
- `references/windows-service-guide.md`: service install/uninstall requirements and `sc.exe` conventions.
- `references/troubleshooting-guide.md`: clean-machine checks and symptom-driven fixes.
- `scripts/*.ps1`: reusable PowerShell helpers for Qt deployment, runtime copying, ZIP/Inno packaging, and dependency checks.
- `templates/*`: starter templates for Inno Setup, CPack, and Windows service scripts.

## Packaging Rules

- Prefer reproducible scripts over manual copying.
- Deploy Release builds with Release Qt DLLs; never mix Debug and Release artifacts in a release package.
- Do not mix MSVC/MinGW Qt builds, Qt major versions, or x86/x64 artifacts.
- Keep `platforms/qwindows.dll` next to the executable under `platforms/`.
- Deploy plugin directories only when needed, but always include required Qt plugin families for the app features: `platforms`, `imageformats`, `sqldrivers`, `styles`, `multimedia`, `tls`, and WebEngine resources when applicable.
- Copy third-party runtime DLLs explicitly from known source directories. Do not rely on `PATH` or a developer machine installation.
- Avoid deleting user data on uninstall unless the user explicitly requests it.
- Use HKCU Run for auto-start by default and do not combine it with Startup-folder auto-start.
- Install Windows services only for service-designed executables. Avoid running normal GUI apps as services.
- Include code-signing and clean-machine verification steps for release installers.

## Output Contracts

For a packaging design, return:

1. Packaging goal
2. Assumptions
3. Directory structure
4. Qt dependency plan
5. Third-party dependency plan
6. Installer plan
7. Portable ZIP plan
8. Scripts/templates to create or modify
9. Verification steps
10. Risks and mitigations

For Inno Setup generation, return:

1. Installer decisions
2. `setup.iss`
3. Required file layout
4. Shortcut and task behavior
5. Registry entries if used
6. Uninstall cleanup
7. Build command
8. Verification steps

For CPack generation, return:

1. CPack goal
2. CMake install rules
3. CPack variables
4. Generator choice
5. Package command
6. Output files
7. Verification steps

For troubleshooting, return:

1. Symptom
2. Most likely causes
3. How to verify
4. Minimal fix
5. Robust packaging fix
6. Script/template changes
7. Clean-machine verification
