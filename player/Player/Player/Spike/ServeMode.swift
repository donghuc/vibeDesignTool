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

/// A trace of a played flow, for finding a fault afterwards: <serve folder>/play.log, started
/// afresh with every play. One line per event a component sent and per screen that appeared,
/// with the seconds since the play started. While a play runs, a second thread asks the main thread for an answer
/// twice a second and notes when none comes for 2 seconds: that is a frozen Player.
nonisolated final class PlayLog: @unchecked Sendable {
    static let shared = PlayLog()
    private let lock = NSLock()
    private var url: URL?
    private var started = Date()
    private var watching = false
    private var watchGeneration = 0   // a watchdog thread runs only while its generation is current

    func start(in folder: URL) {
        lock.lock()
        let file = folder.appendingPathComponent("play.log")
        url = file
        started = Date()
        try? Data().write(to: file)
        let startWatch = !watching
        watching = true
        if startWatch { watchGeneration += 1 }
        let generation = watchGeneration
        lock.unlock()
        note("play started")
        guard startWatch else { return }
        Thread.detachNewThread {
            while PlayLog.shared.isWatching(generation) {
                let answer = DispatchSemaphore(value: 0)
                DispatchQueue.main.async { answer.signal() }
                if answer.wait(timeout: .now() + 2) == .timedOut {
                    PlayLog.shared.note("FROZEN: the main thread has not answered for 2 seconds")
                    answer.wait()
                    PlayLog.shared.note("the main thread answers again")
                }
                Thread.sleep(forTimeInterval: 0.5)
            }
        }
    }

    func isWatching(_ generation: Int) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return watching && generation == watchGeneration
    }

    /// The play ended: the watchdog thread finishes its round and stops. The log stays for reading.
    func stop() {
        lock.lock()
        watching = false
        lock.unlock()
    }

    func note(_ text: String) {
        lock.lock()
        defer { lock.unlock() }
        guard let url else { return }
        let line = String(format: "%8.2f  ", Date().timeIntervalSince(started)) + text + "\n"
        guard let handle = try? FileHandle(forWritingTo: url) else { return }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data(line.utf8))
        try? handle.close()
    }
}

/// A flow being played: the project's screens, its links, and the screens gone through so far.
final class PlaySession: ObservableObject {
    @Published var stack: [String] = []
    /// How the screen now coming in arrives: from the right (forward) or the left. States of the
    /// same screen share an identity, so they change in place; `fade` only shortens the animation
    /// for them (0.25 s instead of 0.28 s).
    @Published var forward = true
    @Published var fade = false
    private(set) var screens: [String: ScreenFile] = [:]
    /// Each screen's own appearance, as its file says: what "light" goes back to.
    private var ownAppearance: [String: String] = [:]
    private var links: [(from: String, on: String, to: String)] = []

    /// The app's light / dark switch during a play: every screen in that mode ("dark"), or as its
    /// file says (nil). The screen on show is drawn again at once; the flow stays where it is.
    func setAppearance(_ value: String?) {
        for key in screens.keys {
            screens[key]?.appearance = value ?? ownAppearance[key] ?? "light"
        }
        objectWillChange.send()
    }

    /// spec: "screens" (folder of the project's screen files), "flow" (the flow file, may be
    /// missing), "start" ("<screen>@<state>", optional), "designSystem" (folder).
    init(spec: [String: JSONValue]) {
        let designSystem = spec["designSystem"]?.stringValue
        var packs: [String: IconPack] = [:]
        if let folder = spec["screens"]?.stringValue,
           let walker = FileManager.default.enumerator(at: URL(fileURLWithPath: folder), includingPropertiesForKeys: nil) {
            var first: String?
            for case let url as URL in walker where url.pathExtension == "json" {
                guard let data = try? Data(contentsOf: url),
                      let raw = try? JSONDecoder().decode(JSONValue.self, from: data),
                      raw.objectValue?["variantOf"] == nil,          // options are not part of a flow
                      raw.objectValue?["screen"] != nil, raw.objectValue?["body"] != nil,   // only screen files, not other JSON
                      var file = try? ScreenFile(data: data) else { continue }
                let productFolder: URL? = designSystem.map {
                    URL(fileURLWithPath: $0).appendingPathComponent("products").appendingPathComponent(file.product)
                } ?? IconPack.productFolder(forScreenFile: url.path)
                if packs[file.product] == nil {
                    packs[file.product] = IconPack(files: IconPack.sourceFiles(productFolder: productFolder))
                }
                file.icons = packs[file.product] ?? IconPack.empty
                file.productFolder = productFolder
                // The app's light/dark switch: every screen of the played flow in that mode.
                let own = file.appearance
                if let appearance = spec["appearance"]?.stringValue, !appearance.isEmpty { file.appearance = appearance }
                let key = "\(file.screen)@\(file.state)"
                screens[key] = file
                ownAppearance[key] = own
                if first == nil || key < first! { first = key }
            }
            var start = spec["start"]?.stringValue
            if let flowPath = spec["flow"]?.stringValue,
               let data = try? Data(contentsOf: URL(fileURLWithPath: flowPath)),
               let flow = try? JSONDecoder().decode(JSONValue.self, from: data) {
                for link in flow.objectValue?["links"]?.arrayValue ?? [] {
                    if let from = link.objectValue?["from"]?.stringValue,
                       let on = link.objectValue?["on"]?.stringValue,
                       let to = link.objectValue?["to"]?.stringValue {
                        links.append((from: from, on: on, to: to))
                    }
                }
                if start == nil { start = flow.objectValue?["start"]?.stringValue }
            }
            if let start, screens[start] != nil { stack = [start] } else if let first { stack = [first] }
        }
        armTimer()
    }

    /// A link whose event is "after:<seconds>" leads on by itself once its screen has been shown
    /// that long (a splash, a success screen). The timed screen is replaced, not kept behind, so
    /// going back from the next screen does not land on it again.
    private var timerToken = 0
    private func armTimer() {
        timerToken += 1
        let token = timerToken
        guard let current = stack.last,
              let link = links.first(where: { $0.from == current && $0.on.hasPrefix("after:") }),
              let seconds = Double(link.on.dropFirst("after:".count)),
              screens[link.to] != nil else { return }
        let target = link.to
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { [weak self] in
            guard let self, self.timerToken == token, self.stack.last == current else { return }
            PlayLog.shared.note("after \(seconds)s on \(current) -> \(target)")
            self.move(to: target, back: false, replace: true)
        }
    }

    /// A component sent an event. A link from the current screen for that event leads on; an
    /// event that reads as going back, with no link of its own, returns to the screen before.
    func emit(_ event: String) {
        guard let current = stack.last else { return }
        if let link = links.first(where: { $0.from == current && $0.on == event }), screens[link.to] != nil {
            let back = stack.count >= 2 && stack[stack.count - 2] == link.to
            PlayLog.shared.note("event \(event) on \(current) -> \(link.to)")
            move(to: link.to, back: back)
        } else if stack.count >= 2, ["back", "close", "cancel", "dismiss"].contains(event) {
            PlayLog.shared.note("event \(event) on \(current) -> back to \(stack[stack.count - 2])")
            move(to: stack[stack.count - 2], back: true)
        } else {
            PlayLog.shared.note("event \(event) on \(current): no link, nothing happens")
        }
    }

    private func move(to key: String, back: Bool, replace: Bool = false) {
        guard let current = stack.last else { return }
        fade = screens[key]?.screen == screens[current]?.screen
        forward = !back
        withAnimation(.easeInOut(duration: fade ? 0.25 : 0.28)) {
            if back { stack.removeLast() } else if replace { stack[stack.count - 1] = key } else { stack.append(key) }
        }
        armTimer()
    }
}

/// The screen a flow is on, with its components sending their events to the session.
struct PlayView: View {
    @ObservedObject var session: PlaySession

    var body: some View {
        ZStack {
            if let key = session.stack.last, let file = session.screens[key] {
                // States of one screen share an identity, so moving between them changes the
                // screen in place: its scroll position stays, rows come and go, and a dialog,
                // sheet or message arrives over what is already there. A different screen slides in.
                ScreenView(file: file)
                    .environment(\.playEmit, { event in session.emit(event) })
                    .onAppear { PlayLog.shared.note("screen appeared: \(file.screen)") }
                    .onDisappear { PlayLog.shared.note("screen gone: \(file.screen)") }
                    // The mode is part of the identity: a light / dark switch builds the screen again,
                    // so every component reads its colours anew (only its scroll position resets).
                    .id(file.screen + "|" + file.appearance)
                    .transition(AnyTransition.asymmetric(
                        insertion: .move(edge: session.forward ? .trailing : .leading),
                        removal: .move(edge: session.forward ? .leading : .trailing)))
            } else {
                Text("This project has no screen to play")
                    .font(.system(size: 13))
                    .foregroundStyle(SemColor.textTertiary)
            }
        }
    }
}

final class ServeModel: ObservableObject {
    @Published var shown: ShownScreen?
    /// Set while a flow is being played; drawing a screen for the canvas ends it.
    @Published var play: PlaySession?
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
            // "play": start playing a project's flow. "stopPlay": true ends it.
            if let playID = request.value(at: ["id"])?.stringValue,
               let playPrefix = request.value(at: ["outPrefix"])?.stringValue {
                var answer: String?
                if let spec = request.value(at: ["play"])?.objectValue {
                    PlayLog.shared.start(in: requestURL.deletingLastPathComponent())
                    let session = PlaySession(spec: spec)
                    shown = nil
                    play = session
                    answer = "ok id=\(playID) play screens=\(session.screens.count) start=\(session.stack.last ?? "none")"
                } else if case .bool(true)? = request.value(at: ["stopPlay"]) {
                    play = nil
                    PlayLog.shared.stop()
                    answer = "ok id=\(playID) play stopped"
                } else if let mode = request.value(at: ["playAppearance"])?.stringValue {
                    // "playAppearance": "dark" or "light" switches the play in place.
                    if let session = play {
                        session.setAppearance(mode == "dark" ? "dark" : nil)
                        answer = "ok id=\(playID) play appearance=\(mode)"
                    } else {
                        answer = "error no play is running"
                    }
                }
                if let answer {
                    try? FileManager.default.removeItem(at: requestURL)
                    try? (answer + "\n").write(toFile: playPrefix + ".done", atomically: true, encoding: .utf8)
                    return
                }
            }
            guard let id = request.value(at: ["id"])?.stringValue,
                  let screenPath = request.value(at: ["screenFile"])?.stringValue,
                  let prefix = request.value(at: ["outPrefix"])?.stringValue else {
                throw NSError(domain: "Serve", code: 1, userInfo: [NSLocalizedDescriptionKey: "The request needs id, screenFile and outPrefix."])
            }
            outPrefix = prefix
            ComponentSystems.reset()   // product.json may have changed since the last request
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
            // "appearance": "dark" or "light" draws this screen in that mode, whatever its file says.
            if let appearance = request.value(at: ["appearance"])?.stringValue, !appearance.isEmpty {
                file.appearance = appearance
            }
            // The product's tokens, read again only when they are another product's, another
            // appearance's or have changed.
            TokenStore.use(productFolder: productFolder, appearance: file.appearance)
            let loaded = Date()

            // "show": false asks for the off-screen image only; the screen on display is left alone.
            var showOnScreen = true
            if case .bool(false)? = request.value(at: ["show"]) { showOnScreen = false }
            // "scrollY": the screen on display is drawn moved up by that many points, with sheets
            // and overlays left out; the caller joins the simulator screenshots of such slices into
            // one tall picture. The off-screen .png always shows the top. "snapshot": false skips
            // the off-screen image.
            var scrollY: CGFloat = 0
            if case .number(let value)? = request.value(at: ["scrollY"]) { scrollY = CGFloat(value) }
            var wantSnapshot = true
            if case .bool(false)? = request.value(at: ["snapshot"]) { wantSnapshot = false }

            var frames: [String: [String: Double]] = [:]
            var didAppear = false
            var appearedAt: Date?
            if showOnScreen {
                box.appeared = nil
                box.frames = [:]
                if play != nil { play = nil; PlayLog.shared.stop() }
                shown = ShownScreen(id: id, file: file, scrollY: scrollY)
                var waits = 0
                while box.appeared != id && waits < 400 {
                    try? await Task.sleep(nanoseconds: 5_000_000)
                    waits += 1
                }
                // Layout reports frames a little after the screen appears. Wait until every top-level
                // part that scrolls has one (the client measures the content's length from them, and a
                // missing one cut tall screens short), at most 300 ms; then a short pause as before.
                let flowing = Set(file.body.filter { ScreenLayer.flow.holds($0) && $0.when == nil && $0.each == nil }.map(\.id))
                var settle = 0
                while settle < 60 && !flowing.isSubset(of: Set(box.frames.keys)) {
                    try? await Task.sleep(nanoseconds: 5_000_000)
                    settle += 1
                }
                try? await Task.sleep(nanoseconds: 30_000_000)
                didAppear = box.appeared == id
                appearedAt = Date()
                for (nodeID, rect) in box.frames {
                    frames[nodeID] = [
                        "x": Double(rect.minX), "y": Double(rect.minY),
                        "width": Double(rect.width), "height": Double(rect.height),
                    ]
                }
                let framesData = try JSONSerialization.data(withJSONObject: frames, options: [.prettyPrinted, .sortedKeys])
                try framesData.write(to: URL(fileURLWithPath: prefix + ".frames.json"))
            }
            let appeared = appearedAt ?? Date()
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
            if let session = model.play {
                PlayView(session: session)
            } else if let shown = model.shown {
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
