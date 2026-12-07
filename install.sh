#!/bin/bash
set -euo pipefail

repository="EasonW3300/FinderNewDocs"
extension_id="io.github.easonw3300.FinderNewDocs.FinderSync"
archive_name="FinderNewDocs-macos-arm64.zip"
release_url="https://github.com/${repository}/releases/download/testing"
destination="${HOME}/Applications/FinderNewDocs.app"
temporary_directory="$(mktemp -d)"
trap 'rm -rf "$temporary_directory"' EXIT

fail() {
    printf '安装失败：%s\n' "$1" >&2
    exit 1
}

printf '正在下载 FinderNewDocs 最新版本…\n'
if command -v gh >/dev/null 2>&1 && \
    gh release download testing --repo "$repository" \
        --pattern "${archive_name}*" --dir "$temporary_directory"; then
    :
else
    if ! curl -fsSL --connect-timeout 10 --max-time 60 --retry 2 \
        -o "${temporary_directory}/${archive_name}" \
        "${release_url}/${archive_name}"; then
        fail "无法下载测试版。请查看 https://github.com/${repository}/releases"
    fi
    if ! curl -fsSL --connect-timeout 10 --max-time 60 --retry 2 \
        -o "${temporary_directory}/${archive_name}.sha256" \
        "${release_url}/${archive_name}.sha256"; then
        fail "缺少 Release 校验文件"
    fi
fi

(cd "$temporary_directory" && shasum -a 256 -c "${archive_name}.sha256") \
    || fail "下载文件校验未通过"
mkdir -p "${temporary_directory}/extracted"
ditto -x -k "${temporary_directory}/${archive_name}" "${temporary_directory}/extracted" \
    || fail "无法解压安装包"
source_app="${temporary_directory}/extracted/FinderNewDocs.app"
[[ -d "$source_app" ]] || fail "安装包中找不到 FinderNewDocs.app"

codesign --verify --deep --strict "$source_app" \
    || fail "App 代码签名校验未通过"
printf '这是个人测试版，使用临时签名，尚未经过 Apple 公证。\n'

mkdir -p "${HOME}/Applications"
backup_app="${temporary_directory}/previous.app"
killall FinderNewDocs 2>/dev/null || true
killall FinderNewDocsFinderSync 2>/dev/null || true
if [[ -e "$destination" ]]; then
    mv "$destination" "$backup_app"
fi
if ! ditto "$source_app" "$destination"; then
    rm -rf "$destination"
    if [[ -d "$backup_app" ]]; then mv "$backup_app" "$destination"; fi
    fail "无法复制 App 到 ${HOME}/Applications"
fi

/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
    -f "$destination"
pluginkit -a "$destination/Contents/PlugIns/FinderNewDocsFinderSync.appex"
open "$destination" || fail "App 已安装，但首次启动失败。请按 macOS 提示在系统设置中允许打开。"

for _ in {1..15}; do
    if pluginkit -m -i "$extension_id" 2>/dev/null | grep -Fq "$extension_id"; then
        break
    fi
    sleep 1
done

if ! pluginkit -m -i "$extension_id" 2>/dev/null | grep -Fq "$extension_id"; then
    fail "App 已安装，但 Finder 扩展尚未被系统发现。请重新打开 FinderNewDocs.app 后重试。"
fi

pluginkit -e use -i "$extension_id" || true
extension_state="$(pluginkit -m -i "$extension_id" 2>/dev/null || true)"
if printf '%s\n' "$extension_state" | grep -Eq "^[[:space:]]*\\+.*${extension_id}"; then
    killall Finder 2>/dev/null || true
    printf '测试版已安装并启用扩展。请在 Finder 文件夹中右键，检查“新建文档”菜单。\n'
else
    printf 'App 已安装。请在“系统设置 → 通用 → 登录项与扩展 → 扩展”中启用 FinderNewDocs。\n'
    open 'x-apple.systempreferences:com.apple.LoginItems-Settings.extension' || true
    exit 2
fi
