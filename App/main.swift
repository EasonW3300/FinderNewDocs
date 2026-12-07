import AppKit
import FinderNewDocsCore

final class FinderNewDocsAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSLog("FinderNewDocs helper ready")
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            guard let request = CreationRequest(url: url) else {
                NSLog("FinderNewDocs ignored invalid request: %@", url.absoluteString)
                continue
            }
            do {
                let created = try DocumentCreator.create(format: request.format, in: request.directory)
                NSLog("FinderNewDocs created: %@", created.path)
                NSWorkspace.shared.activateFileViewerSelecting([created])
            } catch {
                NSLog("FinderNewDocs creation failed: %@", error.localizedDescription)
                let alert = NSAlert()
                alert.messageText = "无法新建文档"
                alert.informativeText = error.localizedDescription
                alert.runModal()
            }
        }
    }
}

let application = NSApplication.shared
let delegate = FinderNewDocsAppDelegate()
application.delegate = delegate
application.run()
