# windows-packaging Skill

这是一个面向 Codex / AI 编程助手的 Windows 桌面应用打包部署 Skill，重点服务 Qt/C++ 项目在 Windows 上的发布、安装、依赖收集和排障。

它的目标不是只解释打包流程，而是帮助 Codex 在实际项目中生成可执行的打包脚本、Inno Setup 安装脚本、CPack 配置、运行时依赖复制脚本、便携版 ZIP 包流程和清机验证清单。

## 主要作用

`windows-packaging` 适用于：

- Qt/C++ Windows 桌面应用打包。
- 使用 `windeployqt` 收集 Qt DLL、`platforms/qwindows.dll`、插件和 WebEngine/QML 资源。
- 复制 FFmpeg、OpenCV、OpenSSL、libusb、厂商 SDK 等第三方运行时 DLL。
- 生成 Inno Setup 安装包配置。
- 生成 CPack ZIP / NSIS 配置。
- 生成便携版 ZIP 包。
- 配置桌面快捷方式、开始菜单快捷方式和可选开机自启动。
- 生成 Windows Service 安装 / 卸载脚本。
- 处理卸载清理、代码签名准备、清机验证和缺 DLL / Qt 插件缺失排障。

它不负责业务逻辑、Qt UI 设计、数据库模型设计、Linux/macOS 打包或应用功能开发。

## 当前项目配置

本仓库已经按 Codex Skill 的项目级目录结构放置：

```text
.agents/
  skills/
    windows-packaging/
      SKILL.md
      references/
      scripts/
      templates/
```

在当前项目中使用时，保持上述目录提交到仓库即可。Codex 在打开这个项目时可以发现并使用 `.agents/skills/windows-packaging` 下的 skill。

如果只想在当前仓库使用，不需要复制到全局目录。

## 全局安装

如果希望在任意 Codex 项目中都能使用这个 skill，可以把 skill 目录复制到 Codex 的全局 skills 目录。

PowerShell 示例：

```powershell
$codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE ".codex" }
$skillsDir = Join-Path $codexHome "skills"
New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null
Copy-Item -Recurse -Force ".agents\skills\windows-packaging" $skillsDir
```

复制后，全局路径通常是：

```text
%USERPROFILE%\.codex\skills\windows-packaging
```

如果设置了 `CODEX_HOME`，则路径是：

```text
%CODEX_HOME%\skills\windows-packaging
```

## 如何使用

在 Codex 中直接点名使用这个 skill：

```text
使用 windows-packaging Skill，帮我为这个 Qt 项目生成 Windows 打包方案。
要求：
1. 使用 Inno Setup。
2. 使用 windeployqt 复制 Qt 依赖。
3. 复制 FFmpeg、OpenCV 和厂商 SDK DLL。
4. 支持桌面快捷方式。
5. 支持可选开机自启。
6. 生成 PowerShell 打包脚本。
7. 生成清机验证清单。
```

也可以针对具体任务使用：

```text
使用 windows-packaging Skill，为当前 CMake + Qt 项目生成 package/windows 目录，包括 copy_qt_deps.ps1、copy_runtime_deps.ps1、package_zip.ps1 和 setup.iss。
```

```text
使用 windows-packaging Skill，排查这个 Windows Qt 程序在客户机器上提示找不到 Qt platform plugin windows 的问题。
```

```text
使用 windows-packaging Skill，把当前项目做成便携版 ZIP 包，并列出清机验证步骤。
```

## Skill 内部资源

核心入口：

- `.agents/skills/windows-packaging/SKILL.md`

参考资料：

- `references/windows-packaging-guide.md`：端到端 Windows 打包流程。
- `references/qt-deploy-guide.md`：Qt / `windeployqt` 部署规则。
- `references/dependency-copy-guide.md`：第三方 DLL 和资源复制规范。
- `references/inno-setup-guide.md`：Inno Setup 安装包规则。
- `references/cpack-guide.md`：CMake / CPack 配置规则。
- `references/registry-autostart-guide.md`：注册表自启动规则。
- `references/windows-service-guide.md`：Windows Service 打包规则。
- `references/troubleshooting-guide.md`：打包排障和清机验证。

可复用脚本：

- `scripts/copy_qt_deps.ps1`
- `scripts/copy_runtime_deps.ps1`
- `scripts/package_zip.ps1`
- `scripts/package_inno.ps1`
- `scripts/check_dependencies.ps1`

模板：

- `templates/setup.iss.template`
- `templates/CPackConfig.cmake.template`
- `templates/install_service.bat.template`
- `templates/uninstall_service.bat.template`

## 典型输出结构

使用该 skill 生成项目打包资源时，推荐输出到：

```text
package/
  windows/
    app/
    installer/
    scripts/
    output/
```

其中 `app/` 是经过验证的运行时目录，安装包和 ZIP 包都应基于同一个 `app/` 目录生成，避免安装版和便携版内容不一致。

## 验证建议

每次修改 skill 后，可以运行基础校验：

```powershell
python "%USERPROFILE%\.codex\skills\.system\skill-creator\scripts\quick_validate.py" ".agents\skills\windows-packaging"
```

如果当前环境的 `python` 不可用，请使用 Codex 工作区提供的 Python 或系统中可用的 Python。
