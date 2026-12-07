import AppKit
import Darwin
import FinderSync
import FinderNewDocsCore

@objc(FinderNewDocsFinderSync)
final class FinderNewDocsFinderSync: FIFinderSync {
    override init() {
        super.init()
        let home = getpwuid(getuid()).map {
            URL(fileURLWithPath: String(cString: $0.pointee.pw_dir), isDirectory: true)
        } ?? FileManager.default.homeDirectoryForCurrentUser
        FIFinderSyncController.default().directoryURLs = [
            home,
            URL(fileURLWithPath: "/Volumes", isDirectory: true)
        ]
        NSLog("FinderNewDocs monitoring %@", home.path)
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        NSLog("FinderNewDocs menu requested: %ld", menuKind.rawValue)
        switch menuKind {
        case .contextualMenuForContainer, .contextualMenuForItems, .contextualMenuForSidebar:
            break
        default:
            return nil
        }

        let menu = NSMenu(title: "FinderNewDocs")
        let parent = NSMenuItem(title: "新建文档", action: nil, keyEquivalent: "")
        let submenu = NSMenu(title: "新建文档")
        let formats: [(String, DocumentFormat)] = [
            ("Word 文档", .docx),
            ("Excel 表格", .xlsx),
            ("Markdown 文档", .md),
            ("PDF 文档", .pdf)
        ]
        for (title, format) in formats {
            let item = NSMenuItem(title: title, action: #selector(createDocument(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = format.rawValue
            submenu.addItem(item)
        }
        parent.submenu = submenu
        menu.addItem(parent)
        return menu
    }

    @objc private func createDocument(_ sender: NSMenuItem) {
        NSLog("FinderNewDocs create action: %@", sender.title)
        guard let rawValue = sender.representedObject as? String,
              let format = DocumentFormat(rawValue: rawValue) else {
            NSLog("FinderNewDocs invalid menu item")
            return
        }
        let controller = FIFinderSyncController.default()
        let target = controller.targetedURL() ?? controller.selectedItemURLs()?.first
        NSLog("FinderNewDocs target: %@", target?.path ?? "nil")
        guard let directory = DocumentDestination.directory(for: target) else {
            NSLog("FinderNewDocs invalid directory")
            showError(DocumentCreationError.invalidDirectory(target ?? URL(fileURLWithPath: "/")))
            return
        }
        do {
            let created = try DocumentCreator.create(format: format, in: directory)
            NSLog("FinderNewDocs created: %@", created.path)
            NSWorkspace.shared.activateFileViewerSelecting([created])
        } catch {
            NSLog("FinderNewDocs creation failed: %@", error.localizedDescription)
            showError(error)
        }
    }

    private func showError(_ error: Error) {
        let message = error.localizedDescription
        Task { @MainActor in
            let alert = NSAlert()
            alert.messageText = "无法新建文档"
            alert.informativeText = message
            alert.runModal()
        }
    }
}
