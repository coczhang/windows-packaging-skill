# Runtime Dependency Copy Guide

Use this guide when copying non-Qt runtime files into the deploy tree.

## Copy Policy

Copy only runtime assets needed by the packaged app:

- `.exe`, `.dll`, `.json`, `.conf`, `.ini`, `.qss`, `.qm`
- plugin directories and runtime resources
- model/data files that the app opens at runtime
- service helper executables when the product includes a service

Do not copy by default:

- `.h`, `.hpp`, `.lib`, `.obj`, `.pdb`, build caches, source files, tests, or IDE files
- Debug artifacts in a Release package
- entire SDK directories when a smaller runtime subset is known

Include PDBs only for a debug/support package or when the user explicitly requests symbols.

## Common Runtime Families

FFmpeg:

```text
avcodec-*.dll
avformat-*.dll
avutil-*.dll
swscale-*.dll
swresample-*.dll
avdevice-*.dll
```

OpenCV:

```text
opencv_world*.dll
opencv_*.dll
```

OpenSSL:

```text
libssl-*.dll
libcrypto-*.dll
libssl*.dll
libcrypto*.dll
```

libusb:

```text
libusb-1.0.dll
```

Vendor SDKs:

```text
VendorSdk.dll
VendorRuntime.dll
plugins\
resources\
```

## Reproducibility Rules

- Prefer explicit source directories over `PATH` discovery.
- Keep one deploy manifest or script invocation that names each runtime source.
- Copy into the validated app root, not directly into an installer staging folder with different contents.
- Preserve subdirectories when a vendor SDK expects relative plugin/resource paths.
- Fail loudly for required sources; warn only for optional feature directories.

## Verification

After copying, run the app from the deploy directory on a clean machine. Also check:

- No DLL is accidentally loaded from a developer SDK on `PATH`.
- The app can access config, models, plugins, and translations by relative path.
- Program Files installs write user data to AppData or another writable location.
