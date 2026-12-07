# FinderNewDocs 设计

## 目标

在 Apple Silicon Mac 的 Finder 中，通过文件夹空白处的右键菜单新建有效的 DOCX、XLSX、Markdown 和单页空白 PDF。用户可以从 Git 克隆仓库，再运行一次 `./install.sh` 完成安装；日常创建文档不依赖终端。

## 交互

- 在文件夹空白处右键：在当前文件夹中创建文档。
- 在文件夹上右键：在该文件夹中创建文档。
- 在文件上右键：在该文件的父文件夹中创建文档。
- 菜单为“新建文档”，包含 Word、Excel、Markdown、PDF 四项。Finder 决定扩展菜单的最终呈现层级。
- 文件默认使用“未命名”作为主文件名。已有同名文件时使用“未命名 2”“未命名 3”等，不覆盖已有文件。
- 创建后在 Finder 中选中新文件；如果选中失败，文件仍算创建成功。

## 架构

1. `FinderNewDocsCore` Swift Package 负责目标目录解析、命名、创建文件和模板资源。DOCX、XLSX 使用项目内验证过的 OOXML 空白模板；Markdown 创建 UTF-8 空文件；PDF 使用系统 Core Graphics 创建一页空白 PDF。
2. `FinderNewDocs.app` 是承载 Finder Sync 扩展的后台代理 App，负责在沙盒外创建文件。Finder 扩展的沙盒无法直接写入任意目标目录。
3. Finder Sync 扩展向 Finder 提供容器和项目右键菜单，通过 `findernewdocs://create` URL 将格式和目标目录交给宿主 App。扩展不添加徽标，也不扫描目录内容。
4. 第一阶段的 `install.sh` 下载同仓库 `testing` 预发布中的临时签名 App，验证归档和代码签名后安装到 `~/Applications`，启动宿主 App，尝试启用扩展并检查注册状态。若 macOS 要求用户手动启用，脚本打开系统设置并给出准确步骤，不报告右键菜单已就绪。
5. 使用者本机不需要 Xcode。项目在 GitHub Actions 的 macOS 环境中构建 Finder Sync 扩展；从源码手动构建 App 的开发者需要完整 Xcode。

## 范围与限制

- 最低支持 macOS 13，首个发布构建为 `arm64`，随后可扩展为 Universal Binary。
- 首版监控用户主目录和 `/Volumes` 下的目录。桌面、文稿、下载和常规外接磁盘必须实测；Finder Sync 对其他路径的覆盖范围和系统版本差异需要真实 Finder 集成测试确定。
- Finder Sync 是 Apple 为同步类 App 提供的扩展点，用于通用“新建文件”存在平台适配风险。若实际测试无法可靠覆盖目标位置，不能把安装命令的成功退出等同于右键菜单可用。
- 用户暂时没有 Apple Developer ID。`testing` 版仅用于个人测试，使用临时签名且未公证；macOS 可能要求用户确认打开。正式版签名公证留待取得发布凭据后完成。
- 安装不增加 `fnd new` 之类的日常命令行创建入口；用户只需运行一次安装命令。

## 当前验证结果

2026-12-07 在 macOS 15.5 Apple Silicon Mac 上，已从 `testing` Release 运行 `./install.sh`，Finder 右键菜单实际创建 DOCX、XLSX、Markdown、PDF。文件类型、OOXML ZIP 完整性和 PDF 页数均已检查。iCloud Drive、外接磁盘及其他 macOS 版本仍需验证。当前测试版没有 Apple 公证。

## 验收

- 四种文件均可由右键菜单创建并由对应应用打开，重复创建不会覆盖原文件。
- `./install.sh` 在 Apple Silicon Mac 上安装测试版并检查扩展状态。菜单是否显示通过 Finder 实际右键验收，不能仅凭脚本状态推断。
- 如果扩展需要用户手动启用，安装过程明确提示并引导至“系统设置 → 通用 → 登录项与扩展”。
- 核心创建逻辑有自动化测试；Finder 菜单、桌面、iCloud Drive、外接磁盘由真机手动验收。
