# FinderNewDocs Implementation Plan

> **For agentic workers:** Execute tasks in order. Each checkbox is a verifiable step; do not claim Finder integration works until it has been tested in Finder on a clean user account.

**Goal:** After `git clone` and one `./install.sh` run, provide a Finder right-click menu that creates valid DOCX, XLSX, Markdown, and PDF files on an Apple Silicon Mac.

**Architecture:** A Swift package owns file creation and template resources. A sandboxed Finder Sync extension supplies the menu and forwards requests through a custom URL scheme to a background host App that writes the file. The installer downloads a verified Release build.

**Tech Stack:** Swift 6, Foundation, Core Graphics, PDFKit for checks, Finder Sync, Xcode, XcodeGen, POSIX shell, GitHub Actions.

## Global Constraints

- macOS 13 or later; first release targets `arm64`.
- The daily interaction is Finder right-click; the shell command is for installation only.
- The generated files must be valid, and existing files must never be overwritten.
- The script must distinguish App installation, extension registration, and a working Finder menu.
- The first `testing` prerelease is ad-hoc signed for personal testing. A later public release needs Developer ID signing and Apple notarization.

---

## File map

- `Package.swift`: core library and its tests.
- `Sources/FinderNewDocsCore/DocumentCreator.swift`: target directory, name allocation, and file creation.
- `Sources/FinderNewDocsCore/DocumentFormat.swift`: supported formats and file extensions.
- `Sources/FinderNewDocsCore/Resources/`: verified OOXML templates.
- `Sources/FinderNewDocsChecks/main.swift`: executable checks using real temporary directories; this machine's Command Line Tools do not include XCTest or Swift Testing.
- `project.yml`: versioned XcodeGen definition of the App and Finder Sync targets.
- `App/`: background host App that handles document creation requests.
- `Extension/`: Finder Sync menu and target resolution.
- `install.sh`: Release download, verification, App install, extension enable attempt, and status check.
- `.github/workflows/`: test and release workflows.
- `README.md`: installation, manual extension enablement, support matrix, and troubleshooting.

## Task 1: Core file creation

**Produces:** `DocumentCreator.create(format:in:) throws -> URL` and `DocumentFormat` with `docx`, `xlsx`, `md`, `pdf` cases.

- [x] Create `Package.swift` with one library target, resources processed from `Sources/FinderNewDocsCore/Resources`, and an executable check target.
- [x] Write checks for each format in a temporary directory. Assert extension and name, DOCX/XLSX ZIP parts, and a one-page PDF.
- [x] Run the checks and confirm they fail because the creator has no implementation.
- [x] Implement format selection and creation: copy bundled DOCX/XLSX templates, create an empty Markdown file, and draw one blank page into a PDF context.
- [x] Run the checks and confirm the four format checks pass.
- [x] Check that a second creation chooses `未命名 2` without changing the first file.
- [x] Check that a nonexistent target directory is rejected.

Verification command:

```bash
swift run FinderNewDocsChecks
```

Expected result: all core tests pass on an `arm64` Mac with Apple Command Line Tools.

## Task 2: Finder App and extension

**Consumes:** `DocumentCreator.create(format:in:)`.

- [ ] Use GitHub Actions' macOS runner with full Xcode for App builds; local Xcode is optional. Verify `xcodebuild -version` in CI. Command Line Tools alone are insufficient for this build.
- [ ] Define App and Finder Sync targets in `project.yml` using XcodeGen; link the local Swift package into the extension, set the extension point to `com.apple.FinderSync`, and generate the Xcode project.
- [ ] Add a host App view showing extension status and the system-settings location for manual enablement.
- [ ] Add Finder Sync menu cases for container, item, and sidebar interactions. Resolve background clicks to the current directory, folder clicks to that folder, and file clicks to their parent directory.
- [ ] Call `DocumentCreator` for all four menu items. Select the newly created file in Finder after successful creation; report creation errors to the user.
- [ ] Set monitored roots to the user's home directory and `/Volumes`; do not request badges or scan folder contents.
- [ ] Build the App and extension with `xcodebuild`; test menu actions manually in Finder on desktop, ordinary folders, iCloud Drive, and an external volume.

Verification commands:

```bash
xcodebuild -version
xcodebuild -project FinderNewDocs.xcodeproj -scheme FinderNewDocs -configuration Debug build
```

Expected result: both targets compile in CI. After downloading that artifact, test all four menu actions locally in Finder and record uncovered locations before broadening monitored roots.

## Task 3: One-command Git installation

**Consumes:** an ad-hoc signed `testing` Release archive for personal testing.

- [ ] Exercise the installer with a published `testing` Release. Verify download failure, checksum failure, code-signature failure, repeated install, and extension-disabled status on a disposable macOS account.
- [x] Implement `./install.sh`: download the latest Release asset and checksum to a temporary directory, verify archive and extracted App, copy to `~/Applications`, and launch the App once so Launch Services discovers its extension.
- [x] Attempt to enable the exact Finder Sync extension identifier using `pluginkit`; query its state. If macOS requires a manual toggle, open “登录项与扩展” and print the remaining step. Actual menu visibility still needs a Finder check.
- [ ] Implement `./uninstall.sh` and test install → reinstall → uninstall on a disposable macOS account.

Verification command:

```bash
./install.sh
```

Expected result: the installed App is verified and the script accurately reports whether the Finder right-click menu is ready.

## Task 4: Release and user documentation

- [ ] Add CI for `swift run FinderNewDocsChecks` and an Xcode App build on Apple Silicon runners.
- [x] Add a build workflow on a macOS ARM runner that builds `arm64`, signs App and extension ad-hoc, and publishes the `testing` prerelease ZIP and checksum on `main` pushes.
- [ ] When Developer ID credentials become available, add a formal Release workflow that signs and notarizes a `.dmg` and script-installable `.zip`.
- [ ] Document `git clone` → `cd FinderNewDocs` → `./install.sh`, the Finder right-click usage, manual extension enablement, and uninstall in `README.md`.
- [ ] On a clean Apple Silicon Mac, install from the Git clone and test all four document types. Verify the created DOCX/XLSX in Microsoft Office or compatible apps and PDF in Preview.

## Verified progress

On 2026-12-07, the GitHub Actions App build succeeded. The test ZIP was installed through `./install.sh` on macOS 15.5 arm64, and Finder's right-click menu created all four formats in a real folder. ZIP integrity and PDF page count were checked. The extension could not write directly because of App Sandbox, so the final implementation forwards creation requests to the background host App. The installer now restarts Finder after updating the extension. DMG packaging is being added to CI. iCloud Drive, external volumes, other macOS releases, and clean-account Gatekeeper behavior remain to be tested.

## Current environment gate

As checked on 2026-12-07, this machine runs macOS 15.5 on `arm64` and has Swift 6.1.2 from Command Line Tools. `xcodebuild -version` fails because full Xcode is not selected or installed. The core runs locally; App builds run in GitHub Actions, so the user does not need to install Xcode.
