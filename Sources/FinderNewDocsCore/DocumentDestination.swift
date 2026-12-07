import Foundation

public enum DocumentDestination {
    public static func directory(for target: URL?) -> URL? {
        guard let target else { return nil }
        let normalizedTarget = target.standardizedFileURL
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: normalizedTarget.path, isDirectory: &isDirectory) else {
            return nil
        }
        return isDirectory.boolValue ? normalizedTarget : normalizedTarget.deletingLastPathComponent()
    }
}
