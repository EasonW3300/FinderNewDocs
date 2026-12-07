# FinderNewDocs

在 Apple Silicon Mac 的 Finder 右键菜单中，新建 Word、Excel、Markdown 和 PDF 文档。

## 从 Git 安装

```bash
git clone https://github.com/EasonW3300/FinderNewDocs.git
cd FinderNewDocs
./install.sh
```

安装只需运行一次脚本。之后在 Finder 文件夹空白处、文件夹或文件上右键，选择“新建文档”及格式，无需再运行终端命令。默认文件名为“未命名”，同名时自动加数字，不覆盖已有文件。

`./install.sh` 下载 [`testing` 测试版](https://github.com/EasonW3300/FinderNewDocs/releases/tag/testing)，核验 SHA-256 与 App 签名，安装到 `~/Applications`，注册并启用 Finder 扩展。脚本会重启 Finder，以加载最新扩展。若系统未自动启用扩展，请前往“系统设置 → 通用 → 登录项与扩展 → 扩展”开启 FinderNewDocs。

## DMG 安装

从 [`testing` Release](https://github.com/EasonW3300/FinderNewDocs/releases/tag/testing) 下载 `FinderNewDocs-macos-arm64.dmg`，打开后将 App 拖入“应用程序”，运行一次 App，并在系统设置中启用 Finder 扩展。更新后如果菜单没有出现，重新打开 Finder。

当前是个人测试版，使用临时签名，**尚未经过 Apple 公证**。macOS 可能要求在“系统设置 → 隐私与安全性”中手动允许打开。正式公开分发仍需要 Apple Developer ID 签名与公证。

## 验证与构建

在 macOS 13 或更新的 Apple Silicon Mac 上，可用 Xcode Command Line Tools 运行核心检查：

```bash
swift run FinderNewDocsChecks
```

使用成品不需要在本机安装完整 Xcode。GitHub Actions 使用 Xcode 构建 App 和 Finder 扩展；从源码自行构建 App 需要完整 Xcode 和 XcodeGen。

已经在 macOS 15.5 的 Finder 中通过右键创建四种文件，确认 DOCX/XLSX 是有效 OOXML 归档，PDF 为一页文档。iCloud Drive、外接磁盘及其他 macOS 版本尚待实测。Finder Sync 的菜单仅在扩展监控的目录中出现，目前监控用户主目录和 `/Volumes`。

设计和实施记录见 [设计说明](docs/superpowers/specs/2026-12-07-finder-new-docs-design.md) 与 [实施计划](docs/superpowers/plans/2026-12-07-finder-new-docs.md)。
