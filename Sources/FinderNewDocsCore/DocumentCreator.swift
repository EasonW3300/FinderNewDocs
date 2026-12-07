import Foundation
import CoreGraphics

public enum DocumentCreationError: Error, LocalizedError {
    case invalidDirectory(URL)
    case missingTemplate(DocumentFormat)
    case pdfGenerationFailed

    public var errorDescription: String? {
        switch self {
        case .invalidDirectory(let url): "目标文件夹不存在：\(url.path)"
        case .missingTemplate(let format): "缺少 \(format.rawValue) 空白模板"
        case .pdfGenerationFailed: "无法生成 PDF 文档"
        }
    }
}

public enum DocumentCreator {
    public static func create(format: DocumentFormat, in directory: URL) throws -> URL {
        let directory = directory.standardizedFileURL
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: directory.path, isDirectory: &isDirectory),
              isDirectory.boolValue else {
            throw DocumentCreationError.invalidDirectory(directory)
        }

        let data = try content(for: format)
        for index in 1...10_000 {
            let name = index == 1 ? "未命名" : "未命名 \(index)"
            let destination = directory.appendingPathComponent("\(name).\(format.rawValue)")
            do {
                try data.write(to: destination, options: .withoutOverwriting)
                return destination
            } catch {
                if FileManager.default.fileExists(atPath: destination.path) { continue }
                throw error
            }
        }
        throw CocoaError(.fileWriteOutOfSpace)
    }

    private static func content(for format: DocumentFormat) throws -> Data {
        switch format {
        case .docx, .xlsx:
            guard let url = Bundle.module.url(forResource: "blank", withExtension: format.rawValue) else {
                throw DocumentCreationError.missingTemplate(format)
            }
            return try Data(contentsOf: url)
        case .md:
            return Data()
        case .pdf:
            return try blankPDF()
        }
    }

    private static func blankPDF() throws -> Data {
        let result = NSMutableData()
        guard let consumer = CGDataConsumer(data: result as CFMutableData) else {
            throw DocumentCreationError.pdfGenerationFailed
        }
        var page = CGRect(x: 0, y: 0, width: 595, height: 842)
        guard let context = CGContext(consumer: consumer, mediaBox: &page, nil) else {
            throw DocumentCreationError.pdfGenerationFailed
        }
        context.beginPDFPage(nil)
        context.endPDFPage()
        context.closePDF()
        return result as Data
    }
}
