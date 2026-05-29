# Windows Service Guide

Use this guide only when packaging a real background service executable.

## Service Suitability

Create a Windows service package only when:

- The executable is implemented as a service and can run without an interactive desktop.
- The service handles start, stop, and shutdown control events correctly.
- Logs, config, and data paths do not require interactive user profile assumptions.

Avoid installing normal GUI applications as services. Keep GUI and service executables separate when possible.

## Install Command

`sc.exe` requires spaces after option names such as `binPath=` and `start=`:

```bat
sc create MyService binPath= "C:\Program Files\MyCompany\MyApp\MyService.exe" start= auto DisplayName= "My Service"
sc start MyService
```

## Uninstall Command

```bat
sc stop MyService
sc delete MyService
```

Stopping may return a non-zero code when the service is already stopped. Deleting should happen after stop has been attempted.

## Packaging Rules

- Administrator rights are required.
- Stop the service before replacing or uninstalling files.
- Do not delete service data/logs unless explicitly requested.
- If the service depends on VC runtime or Qt DLLs, deploy them exactly like the main app.
- If Inno Setup installs a service, set `PrivilegesRequired=admin` and make service creation/removal explicit in `[Run]` and `[UninstallRun]`.
