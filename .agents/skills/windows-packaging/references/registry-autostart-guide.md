# Registry Auto-Start Guide

Use this guide when an app should optionally start with Windows.

## Preferred Location

Use per-user startup by default:

```text
HKCU\Software\Microsoft\Windows\CurrentVersion\Run
```

Use machine-wide startup only when explicitly required:

```text
HKLM\Software\Microsoft\Windows\CurrentVersion\Run
```

HKLM requires administrator privileges and affects all users.

## Value Pattern

Quote the executable and add a startup argument when the app needs to distinguish auto-start launch:

```text
"C:\Program Files\MyCompany\MyApp\MyApp.exe" -auto_run
```

## Rules

- Do not enable both Run registry and Startup-folder shortcuts for the same app.
- Make auto-start an installer task unless product requirements say it must always be on.
- Remove the registry value on uninstall.
- Keep the value name stable across upgrades.
- Avoid auto-start for helper tools that should only launch with the main app.

## Inno Setup Snippet

```ini
[Tasks]
Name: "autostart"; Description: "Start with Windows"; GroupDescription: "Additional tasks:"; Flags: unchecked

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; \
    ValueType: string; ValueName: "{#MyAppName}"; \
    ValueData: """{app}\{#MyAppExeName}"" -auto_run"; \
    Flags: uninsdeletevalue; Tasks: autostart
```
