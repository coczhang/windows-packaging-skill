# Qt Windows Deployment Guide

Use this guide when deploying a Qt application with `windeployqt` or diagnosing Qt runtime/plugin issues.

## Baseline Command

Run `windeployqt` against the executable that will ship:

```powershell
windeployqt --release --compiler-runtime MyApp.exe
```

For Qt WebEngine:

```powershell
windeployqt --release --compiler-runtime --webengine MyApp.exe
```

For QML apps, include all QML import roots used by the project:

```powershell
windeployqt --release --compiler-runtime --qmldir C:\path\to\qml MyApp.exe
```

## Required Baseline

Every Qt GUI package must include:

- Qt runtime DLLs that match the app's Qt version, compiler, architecture, and build type.
- `platforms/qwindows.dll` under an executable-adjacent `platforms` folder.
- The MSVC runtime when the package must run without the Visual C++ Redistributable installed.

## Feature-Driven Plugin Folders

Include these when the app uses the related feature:

- `imageformats`: PNG/JPEG/ICO/SVG image loading beyond compiled resources.
- `sqldrivers`: Qt SQL drivers such as SQLite, MySQL, PostgreSQL, or ODBC.
- `tls`: Qt 6 TLS backend plugins when HTTPS/TLS is used.
- `styles`: style plugins when the app selects a non-default style.
- `multimedia`: Qt Multimedia backends.
- `qml` or QML import output: Qt Quick/QML apps.
- WebEngine resources, subprocess, and translations: Qt WebEngine apps.

## Release Hygiene

- Do not mix Debug and Release Qt DLLs.
- Do not mix MSVC and MinGW artifacts.
- Do not mix x86 and x64 artifacts.
- Do not mix Qt major/minor versions across DLLs and plugins.
- Keep Qt deployment deterministic by using an explicit Qt bin path, not whichever `windeployqt` happens to be first on `PATH`.

## Common Symptoms

`Could not find or load the Qt platform plugin "windows"`:

- Verify `platforms/qwindows.dll` exists below the executable directory.
- Verify `qwindows.dll` comes from the same Qt build as the app.
- Check that the working directory is not hiding the deployed plugin path.

HTTPS fails:

- Verify OpenSSL runtime DLLs and/or the Qt `tls` plugins.
- Verify OpenSSL DLL names match the Qt version and compiler.

SQLite or database access fails:

- Verify `sqldrivers/qsqlite.dll` or the required driver plugin exists.
- Verify database client DLLs are copied when using MySQL/PostgreSQL/ODBC.

WebEngine shows a blank page:

- Re-run `windeployqt --webengine`.
- Verify resources, subprocess executable, locales/translations, and QtWebEngine DLLs.
