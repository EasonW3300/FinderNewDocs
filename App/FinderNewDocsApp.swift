import SwiftUI

@main
struct FinderNewDocsApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(alignment: .leading, spacing: 12) {
                Text("FinderNewDocs").font(.title)
                Text("安装后，请在 Finder 文件夹中右键，选择“新建文档”。")
                Text("如果未看到菜单，请在“系统设置 → 通用 → 登录项与扩展 → 扩展”中启用 FinderNewDocs。")
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .frame(minWidth: 420)
        }
    }
}
