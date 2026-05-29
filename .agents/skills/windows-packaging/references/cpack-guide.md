# CPack Guide For Windows Qt Applications

Use this guide when a project wants package generation through CMake/CPack.

## Recommended Role

- Use CPack ZIP for portable packages and CI artifacts.
- Use CPack NSIS only when the project intentionally wants a CMake-managed installer.
- Prefer Inno Setup for customized Windows installers with richer tasks, registry entries, service handling, or release polish.

## Minimal Install Rules

```cmake
include(GNUInstallDirs)

install(TARGETS MyApp
    RUNTIME DESTINATION .
)

install(DIRECTORY "${CMAKE_SOURCE_DIR}/resources/"
    DESTINATION resources
    OPTIONAL
)
```

For Qt apps, CPack does not replace `windeployqt`. Run Qt/runtime deployment into the install tree or invoke deployment as a separate packaging step.

## ZIP Package Variables

```cmake
set(CPACK_PACKAGE_NAME "MyApp")
set(CPACK_PACKAGE_VENDOR "MyCompany")
set(CPACK_PACKAGE_VERSION "1.0.0")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Qt Windows desktop application")
set(CPACK_SYSTEM_NAME "windows-x64")
set(CPACK_PACKAGE_FILE_NAME "${CPACK_PACKAGE_NAME}-${CPACK_PACKAGE_VERSION}-${CPACK_SYSTEM_NAME}")
set(CPACK_GENERATOR "ZIP")
include(CPack)
```

## NSIS Variables

```cmake
set(CPACK_GENERATOR "NSIS")
set(CPACK_NSIS_DISPLAY_NAME "MyApp")
set(CPACK_NSIS_PACKAGE_NAME "MyApp")
set(CPACK_NSIS_ENABLE_UNINSTALL_BEFORE_INSTALL ON)
```

## Build Commands

```powershell
cmake --install build --config Release --prefix package/windows/app
cpack --config build/CPackConfig.cmake -C Release
```

## Pitfalls

- Duplicating install logic across CMake, PowerShell, and Inno Setup causes drift.
- CPack ZIPs may omit Qt plugins if deployment is not wired explicitly.
- NSIS customization is more limited than Inno Setup for many desktop release workflows.
