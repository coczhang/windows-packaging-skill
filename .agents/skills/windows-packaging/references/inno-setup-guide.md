# Inno Setup Guide

Use this guide when generating or editing an Inno Setup installer for a validated app root.

## Recommended Defaults

```ini
[Setup]
AppName=MyApp
AppVersion=1.0.0
AppPublisher=MyCompany
DefaultDirName={autopf}\MyCompany\MyApp
DefaultGroupName=MyApp
OutputDir=..\output
OutputBaseFilename=MyApp_Setup_v1.0.0
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
```

Use `PrivilegesRequired=lowest` for per-user installers. Use administrator privileges only when installing services, machine-wide auto-start, drivers, or Program Files machine-wide behavior is required.

## Files

Copy a single validated app tree:

```ini
[Files]
Source: "..\app\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
```

This keeps the installer aligned with the portable ZIP package.

## Shortcuts

Create Start Menu shortcuts by default. Make desktop shortcuts optional:

```ini
[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional tasks:"; Flags: unchecked

[Icons]
Name: "{group}\MyApp"; Filename: "{app}\MyApp.exe"; WorkingDir: "{app}"
Name: "{userdesktop}\MyApp"; Filename: "{app}\MyApp.exe"; WorkingDir: "{app}"; Tasks: desktopicon
```

Use `{userdesktop}` with per-user installers.

## Auto-Start

Prefer HKCU Run and make it an optional task:

```ini
[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; \
    ValueType: string; ValueName: "MyApp"; \
    ValueData: """{app}\MyApp.exe"" -auto_run"; \
    Flags: uninsdeletevalue; Tasks: autostart
```

Do not also create a Startup-folder shortcut.

## Uninstall Cleanup

Delete only generated runtime folders inside `{app}` by default:

```ini
[UninstallDelete]
Type: filesandordirs; Name: "{app}\logs"
Type: filesandordirs; Name: "{app}\cache"
```

Do not delete AppData, user projects, databases, or downloaded content unless explicitly requested.

## Release Concerns

- Add a stable `AppId` and keep it unchanged for upgrades.
- Enable close/restart behavior when replacing running binaries.
- Use a real icon only when the icon file exists; a missing `SetupIconFile` fails the build.
- Sign the final installer and shipped executables when release policy requires it.
- Test install, launch, uninstall, reinstall, and upgrade over an existing version.
