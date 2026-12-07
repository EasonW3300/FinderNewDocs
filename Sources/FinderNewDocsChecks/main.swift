import Foundation
import PDFKit
import FinderNewDocsCore

struct CheckFailure: Error, CustomStringConvertible {
    let description: String
}

func check(_ condition: @autoclosure () throws -> Bool, _ message: String) throws {
    if try !condition() { throw CheckFailure(description: message) }
}

func inTemporaryDirectory(_ body: (URL) throws -> Void) throws {
    let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("FinderNewDocsChecks-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    try body(directory)
}

func archiveEntries(at url: URL) throws -> [String] {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
    process.arguments = ["-Z", "-1", url.path]
    let output = Pipe()
    process.standardOutput = output
    process.standardError = Pipe()
    try process.run()
    process.waitUntilExit()
    try check(process.terminationStatus == 0, "\(url.lastPathComponent) is not a readable ZIP")
    let data = output.fileHandleForReading.readDataToEndOfFile()
    return String(decoding: data, as: UTF8.self).split(separator: "\n").map(String.init)
}

let checks: [(String, () throws -> Void)] = [
    ("DOCX", {
        try inTemporaryDirectory { directory in
            let url = try DocumentCreator.create(format: .docx, in: directory)
            try check(url.lastPathComponent == "未命名.docx", "wrong DOCX filename")
            try check(archiveEntries(at: url).contains("word/document.xml"), "missing Word document part")
        }
    }),
    ("XLSX", {
        try inTemporaryDirectory { directory in
            let url = try DocumentCreator.create(format: .xlsx, in: directory)
            let entries = try archiveEntries(at: url)
            try check(url.lastPathComponent == "未命名.xlsx", "wrong XLSX filename")
            try check(entries.contains("xl/workbook.xml"), "missing workbook part")
            try check(entries.contains("xl/worksheets/sheet1.xml"), "missing worksheet part")
        }
    }),
    ("Markdown", {
        try inTemporaryDirectory { directory in
            let url = try DocumentCreator.create(format: .md, in: directory)
            try check(url.lastPathComponent == "未命名.md", "wrong Markdown filename")
            try check(try Data(contentsOf: url).isEmpty, "Markdown file is not empty")
        }
    }),
    ("PDF", {
        try inTemporaryDirectory { directory in
            let url = try DocumentCreator.create(format: .pdf, in: directory)
            try check(url.lastPathComponent == "未命名.pdf", "wrong PDF filename")
            try check(PDFDocument(url: url)?.pageCount == 1, "PDF does not have one page")
        }
    }),
    ("name collision", {
        try inTemporaryDirectory { directory in
            let first = try DocumentCreator.create(format: .md, in: directory)
            try "keep".write(to: first, atomically: true, encoding: .utf8)
            let second = try DocumentCreator.create(format: .md, in: directory)
            try check(second.lastPathComponent == "未命名 2.md", "wrong collision name")
            try check(try String(contentsOf: first, encoding: .utf8) == "keep", "first file changed")
        }
    }),
    ("missing directory", {
        try inTemporaryDirectory { directory in
            let missing = directory.appendingPathComponent("missing", isDirectory: true)
            do {
                _ = try DocumentCreator.create(format: .md, in: missing)
                throw CheckFailure(description: "missing directory was accepted")
            } catch let error as CheckFailure {
                throw error
            } catch {
                // The creator must reject a nonexistent destination.
            }
        }
    }),
    ("target folder", {
        try inTemporaryDirectory { directory in
            let resolved = DocumentDestination.directory(for: directory)
            try check(resolved == directory, "folder target did not resolve to itself")
        }
    }),
    ("target file", {
        try inTemporaryDirectory { directory in
            let file = directory.appendingPathComponent("sample.txt")
            try Data().write(to: file)
            let resolved = DocumentDestination.directory(for: file)
            try check(resolved == directory, "file target did not resolve to its parent")
        }
    }),
    ("creation request", {
        try inTemporaryDirectory { directory in
            let request = CreationRequest(format: .md, directory: directory)
            let decoded = CreationRequest(url: request.url)
            try check(decoded?.format == .md, "request format was lost")
            try check(decoded?.directory == directory, "request directory was lost")
            try check(CreationRequest(url: URL(string: "findernewdocs://create?format=bad&directory=/tmp")!) == nil,
                      "invalid format was accepted")
            try check(CreationRequest(url: URL(string: "findernewdocs://create?format=md&directory=relative")!) == nil,
                      "relative directory was accepted")
        }
    })
]

var failures = 0
for (name, run) in checks {
    do {
        try run()
        print("PASS \(name)")
    } catch {
        failures += 1
        print("FAIL \(name): \(error)")
    }
}
if failures > 0 { exit(1) }
