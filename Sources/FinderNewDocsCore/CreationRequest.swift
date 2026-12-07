import Foundation

public struct CreationRequest {
    public let format: DocumentFormat
    public let directory: URL

    public init(format: DocumentFormat, directory: URL) {
        self.format = format
        self.directory = directory.standardizedFileURL
    }

    public var url: URL {
        var components = URLComponents()
        components.scheme = "findernewdocs"
        components.host = "create"
        components.queryItems = [
            URLQueryItem(name: "format", value: format.rawValue),
            URLQueryItem(name: "directory", value: directory.path)
        ]
        return components.url!
    }

    public init?(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme == "findernewdocs",
              components.host == "create",
              components.path.isEmpty,
              let items = components.queryItems,
              items.count == 2,
              let rawFormat = items.first(where: { $0.name == "format" })?.value,
              let format = DocumentFormat(rawValue: rawFormat),
              let path = items.first(where: { $0.name == "directory" })?.value,
              path.hasPrefix("/") else {
            return nil
        }
        self.init(format: format, directory: URL(fileURLWithPath: path, isDirectory: true))
    }
}
