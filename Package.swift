// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FinderNewDocs",
    platforms: [.macOS(.v13)],
    products: [.library(name: "FinderNewDocsCore", targets: ["FinderNewDocsCore"])],
    targets: [
        .target(name: "FinderNewDocsCore", resources: [.process("Resources")]),
        .executableTarget(
            name: "FinderNewDocsChecks",
            dependencies: ["FinderNewDocsCore"],
            linkerSettings: [.linkedFramework("PDFKit")]
        )
    ]
)
