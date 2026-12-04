// Spike S1: the Player stays running and shows screen files on request.
//
// Launch with `-serveDir <folder>`. The Player writes `<folder>/ready`, then watches the
// folder for files ending in `.request.json`:
//
//   { "id": "001", "screenFile": "/abs/screen.json", "outPrefix": "/abs/out/001", "show": true,
//     "designSystem": "/abs/design-system" }
//
// "designSystem" is optional. With it, the product's icons, images and overrides are read from
// <designSystem>/products/<the screen's product>, wherever the screen file itself is (a
// designer's project). Without it, the product is the nearest folder above the screen file
// that has a product.json.
//
// "show": false renders the off-screen image only and leaves the screen on display alone.
//
// For each request it shows the screen, then writes:
//   <outPrefix>.frames.json   node id -> frame in screen points (for matching a tap to a node)
//   <outPrefix>.png           the screen rendered off screen at 393 x 852, 3x (iOS only)
//   <outPrefix>.done          one line: ok or error, with timings in milliseconds

import SwiftUI
import Combine

/// Written by SwiftUI callbacks, read by the serve loop. Both run on the main thread.
final class ServeBox: @unchecked Sendable {
    var appeared: String?
    var frames: [String: CGRect] = [:]
}

struct ShownScreen {
    let id: String
    let file: ScreenFile
    /// Points the content is moved up by, for pictures of what lies below the first screenful.
    var scrollY: CGFloat = 0
}

final class ServeModel: ObservableObject {
    @Published var shown: ShownScreen?
    let box = ServeBox()
    /// Icon packs are kept between requests and read again only when a pack file changes.
    private var iconPack = IconPack.empty
    private var iconStamp = ""

    @MainActor func run(directory: String) async {
        let folder = URL(fileURLWithPath: directory)
        try? "ready\n".write(to: folder.appendingPathComponent("ready"), atomically: true, encoding: .utf8)
        while !Task.isCancelled {
            if let request = nextRequest(in: folder) {
                await handle(request)
            } else {
                try? await Task.sleep(nanoseconds: 10_000_000)
            }
        }
    }

    private func nextRequest(in folder: URL) -> URL? {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return files
            .filter { $0.lastPathComponent.hasSuffix(".request.json") }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .first
    }

    @MainActor private func handle(_ requestURL: URL) async {
        let start = Date()
        var outPrefix: String?
        var line: String
        do {
            let request = try JSONDecoder().decode(JSONValue.self, from: Data(contentsOf: requestURL))
            guard let id = request.value(at: ["id"])?.stringValue,
                  let screenPath = request.value(at: ["screenFile"])?.stringValue,
                  let prefix = request.value(at: ["outPrefix"])?.stringValue else {
                throw NSError(domain: "Serve", code: 1, userInfo: [NSLocalizedDescriptionKey: "The request needs id, screenFile and outPrefix."])
            }
            outPrefix = prefix
            var file = try ScreenFile(data: Data(contentsOf: URL(fileURLWithPath: screenPath)))
            let productFolder: URL?
            if let designSystem = request.value(at: ["designSystem"])?.stringValue, !file.product.isEmpty {
                productFolder = URL(fileURLWithPath: designSystem).appendingPathComponent("products").appendingPathComponent(file.product)
            } else {
                productFolder = IconPack.productFolder(forScreenFile: screenPath)
            }
            let iconFiles = IconPack.sourceFiles(productFolder: productFolder)
            let stamp = IconPack.stamp(iconFiles)
            if stamp != iconStamp {
                iconPack = IconPack(files: iconFiles)
                iconStamp = stamp
            }
            file.icons = iconPack
            file.productFolder = productFolder
            let loaded = Date()

            // "show": false asks for the off-screen image only; the screen on display is left alone.
            var showOnScreen = true
            if case .bool(false)? = request.value(at: ["show"]) { showOnScreen = false }
            // "scrollY": the content is drawn moved up by that many points, with sheets and overlays
            // left out; the caller joins such pictures into one tall one. "snapshot": false skips
            // the off-screen image.
            var scrollY: CGFloat = 0
            if case .number(let value)? = request.value(at: ["scrollY"]) { scrollY = CGFloat(value) }
            var wantSnapshot = true
            if case .bool(false)? = request.value(at: ["snapshot"]) { wantSnapshot = false }

            var frames: [String: [String: Double]] = [:]
            var didAppear = false
            if showOnScreen {
                box.appeared = nil
                box.frames = [:]
                shown = ShownScreen(id: id, file: file, scrollY: scrollY)
                var waits = 0
                while box.appeared != id && waits < 400 {
                    try? await Task.sleep(nanoseconds: 5_000_000)
                    waits += 1
                }
                // One more short pause so layout has finished and frames have been reported.
                try? await Task.sleep(nanoseconds: 30_000_000)
                didAppear = box.appeared == id
                for (nodeID, rect) in box.frames {
                    frames[nodeID] = [
                        "x": Double(rect.minX), "y": Double(rect.minY),
                        "width": Double(rect.width), "height": Double(rect.height),
                    ]
                }
                let framesData = try JSONSerialization.data(withJSONObject: frames, options: [.prettyPrinted, .sortedKeys])
                try framesData.write(to: URL(fileURLWithPath: prefix + ".frames.json"))
            }
            let appeared = Date()
            let framesWritten = Date()

            var snapshot = "skipped"
            #if canImport(UIKit)
            if !wantSnapshot {
                snapshot = "skipped"
            } else if let png = Snapshotter.png(for: file) {
                try png.write(to: URL(fileURLWithPath: prefix + ".png"))
                snapshot = "ok"
            } else {
                snapshot = "empty"
            }
            #endif
            let end = Date()

            func ms(_ from: Date, _ to: Date) -> Int { Int((to.timeIntervalSince(from) * 1000).rounded()) }
            line = "ok id=\(id) shown=\(showOnScreen) frames=\(frames.count) appeared=\(didAppear)"
                + " loadMs=\(ms(start, loaded)) appearMs=\(ms(loaded, appeared))"
                + " snapshot=\(snapshot) snapshotMs=\(ms(framesWritten, end)) totalMs=\(ms(start, end))"
                + " icons=\(file.icons.icons.count) iconsMissing=\(file.missingIcons.joined(separator: ","))"
                + " iconProblems=\(file.icons.problems.joined(separator: ";"))"
        } catch {
            line = "error \(error.localizedDescription)"
        }
        try? FileManager.default.removeItem(at: requestURL)
        let donePath = (outPrefix ?? requestURL.path) + ".done"
        try? (line + "\n").write(toFile: donePath, atomically: true, encoding: .utf8)
    }
}

struct ServeView: View {
    let directory: String
    @StateObject private var model = ServeModel()

    var body: some View {
        let box = model.box
        ZStack {
            SemColor.surfaceBase.ignoresSafeArea()
            if let shown = model.shown {
                // onAppear sits inside the id, so it fires again for every new screen.
                ScreenView(file: shown.file, scrollY: shown.scrollY)
                    .onAppear { box.appeared = shown.id }
                    .id(shown.id)
                    .onPreferenceChange(NodeFrameKey.self) { value in
                        box.frames = value
                    }
            } else {
                Text("Player is waiting for a screen")
                    .font(.system(size: 13))
                    .foregroundStyle(SemColor.textTertiary)
            }
        }
        .task {
            await model.run(directory: directory)
        }
    }
}

#if canImport(UIKit)
import UIKit

enum Snapshotter {
    /// Renders the screen off screen. No status bar and no scroll view.
    @MainActor static func png(for file: ScreenFile) -> Data? {
        let content = SnapshotScreen(file: file).frame(width: 393, height: 852)
        let renderer = ImageRenderer(content: content)
        renderer.scale = 3
        return renderer.uiImage?.pngData()
    }
}
#endif
