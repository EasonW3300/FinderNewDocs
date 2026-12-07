# FinderNewDocs

在 Apple Silicon Mac 的 Finder 右键菜单中新建 Word、Excel、Markdown 和 PDF 文档。

## 当前进度

项目正在构建中。已完成并验证四种文件的创建核心、默认命名和重名保护。Finder Sync 扩展、`./install.sh` 和 GitHub Actions 测试版构建配置已经写入仓库，但远程构建与 Finder 右键实测尚未完成。在 `testing` Release 出现之前，安装脚本会明确报错。

## 目标安装方式

```bash
git clone https://github.com/EasonW3300/FinderNewDocs.git
cd FinderNewDocs
./install.sh
```

运行一次安装脚本后，日常从 Finder 右键菜单选择“新建文档”。如果 macOS 要求用户启用 Finder 扩展，安装脚本会打开对应设置并提示操作。

当前安装脚本下载的是 `testing` 预发布版。它使用临时签名，尚未经过 Apple 公证；macOS 可能要求你在系统设置中确认打开。正式公证版需要 Apple Developer ID，计划在后续具备签名凭据时发布。

## 当前可运行的验证

需要 Apple Silicon Mac 和 Xcode Command Line Tools：

```bash
swift run FinderNewDocsChecks
```

Finder Sync 扩展由 GitHub Actions 的 macOS 环境构建。使用成品不需要在本机安装 Xcode；仅从源码构建 App 时才需要完整 Xcode。

设计与实施步骤见 [设计说明](docs/superpowers/specs/2026-12-07-finder-new-docs-design.md) 和 [实施计划](docs/superpowers/plans/2026-12-07-finder-new-docs.md)。
