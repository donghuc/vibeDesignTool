// Icons drawn from data. The Player reads icon packs (icons.json) at run time, so a new or
// corrected icon needs no Player build. Packs are built by tools/icon-pack/build.py.
//
// A pack entry: { "w": 24, "h": 24, "layers": [ ... ] }. Each layer has one paint:
//   { "d": "M 1 2 L 3 4 C 5 6 7 8 9 10 Z", "fill": <colour>, "rule": "evenodd", "opacity": 0.5 }
//   { "d": "...", "stroke": <colour>, "width": 1.5, "cap": "round", "join": "round", "miter": 4 }
// A layer can also be a group, { "opacity": 0.4, "layers": [ ... ] }: its layers are drawn
// together and then faded as one, so overlapping shapes do not darken (two-tone icons).
// <colour> is "container" (the colour of the component the icon sits in), a token name
// ("sem.accent.brand.subtle", "color.brand.400") or a literal "#rrggbb".
// Path data uses only M, L, C and Z with absolute coordinates, separated by spaces.

import SwiftUI

struct IconLayer {
    enum Paint {
        case fill(evenOdd: Bool)
        case stroke(width: CGFloat, cap: CGLineCap, join: CGLineJoin, miter: CGFloat)
        case group([IconLayer])
    }

    let d: String
    let color: String
    let paint: Paint
    let opacity: Double
    /// The outline, read from `d` the first time the layer is drawn and kept.
    private let parsed = ParsedOutline()

    init?(json: JSONValue) {
        guard let object = json.objectValue else { return nil }
        self.opacity = object["opacity"]?.doubleValue ?? 1
        if let rawLayers = object["layers"]?.arrayValue {
            let layers = rawLayers.compactMap { IconLayer(json: $0) }
            guard layers.count == rawLayers.count else { return nil }
            self.d = ""
            self.color = ""
            self.paint = .group(layers)
            return
        }
        guard let d = object["d"]?.stringValue else { return nil }
        self.d = d
        if let fill = object["fill"]?.stringValue {
            self.color = fill
            self.paint = .fill(evenOdd: object["rule"]?.stringValue == "evenodd")
        } else if let stroke = object["stroke"]?.stringValue {
            self.color = stroke
            let cap: CGLineCap
            switch object["cap"]?.stringValue {
            case "round": cap = .round
            case "square": cap = .square
            default: cap = .butt
            }
            let join: CGLineJoin
            switch object["join"]?.stringValue {
            case "round": join = .round
            case "bevel": join = .bevel
            default: join = .miter
            }
            self.paint = .stroke(
                width: CGFloat(object["width"]?.doubleValue ?? 1),
                cap: cap,
                join: join,
                miter: CGFloat(object["miter"]?.doubleValue ?? 4)
            )
        } else {
            return nil
        }
    }

    /// The layer's outline, scaled and moved by `transform`.
    func path(_ transform: CGAffineTransform) -> Path {
        parsed.outline(of: d).applying(transform)
    }

    nonisolated fileprivate static func read(_ d: String) -> Path {
        var path = Path()
        let parts = d.split(separator: " ")
        var index = 0
        func point(_ offset: Int) -> CGPoint {
            CGPoint(x: Double(parts[index + offset]) ?? 0, y: Double(parts[index + offset + 1]) ?? 0)
        }
        while index < parts.count {
            switch parts[index] {
            case "M" where index + 2 <= parts.count - 1:
                path.move(to: point(1))
                index += 3
            case "L" where index + 2 <= parts.count - 1:
                path.addLine(to: point(1))
                index += 3
            case "C" where index + 6 <= parts.count - 1:
                path.addCurve(to: point(5), control1: point(1), control2: point(3))
                index += 7
            case "Z":
                path.closeSubpath()
                index += 1
            default:
                // Anything else is a broken pack entry: stop here and draw what was read.
                index = parts.count
            }
        }
        return path
    }
}

/// Holds a layer's outline once read. A class, so a copy of the layer shares what was read.
nonisolated final class ParsedOutline: @unchecked Sendable {
    private let lock = NSLock()
    private var path: Path?

    func outline(of d: String) -> Path {
        lock.lock()
        defer { lock.unlock() }
        if let path { return path }
        let read = IconLayer.read(d)
        path = read
        return read
    }
}

struct IconDef {
    let width: CGFloat
    let height: CGFloat
    let layers: [IconLayer]

    init?(json: JSONValue) {
        guard let object = json.objectValue,
              let width = object["w"]?.doubleValue, width > 0,
              let height = object["h"]?.doubleValue, height > 0,
              let rawLayers = object["layers"]?.arrayValue else { return nil }
        self.width = CGFloat(width)
        self.height = CGFloat(height)
        self.layers = rawLayers.compactMap { IconLayer(json: $0) }
        if layers.count != rawLayers.count { return nil }
    }
}

/// The icons a product can use: its icon sources merged in order, later sources winning.
struct IconPack {
    var icons: [String: IconDef] = [:]
    /// What went wrong while loading, for the done line. Empty when all is well.
    var problems: [String] = []

    static let empty = IconPack()

    init() {}

    init(files: [URL]) {
        for url in files {
            guard let data = try? Data(contentsOf: url),
                  let root = try? JSONDecoder().decode(JSONValue.self, from: data),
                  root.value(at: ["format"])?.stringValue == "vdt-icons/1",
                  let entries = root.value(at: ["icons"])?.objectValue else {
                problems.append("cannot read \(url.lastPathComponent) in \(url.deletingLastPathComponent().lastPathComponent)")
                continue
            }
            for (name, entry) in entries {
                if let icon = IconDef(json: entry) {
                    icons[name] = icon
                } else {
                    problems.append("broken icon \(name)")
                }
            }
        }
    }

    /// Finds the packs for a screen file: walks up to the product's folder (the one with
    /// product.json), reads its "icons" list, and resolves each entry against the design
    /// system folder (the one that contains "foundation"). A source with no icons.json yet
    /// is skipped.
    static func sourceFiles(forScreenFile path: String) -> [URL] {
        sourceFiles(productFolder: productFolder(forScreenFile: path))
    }

    /// The same, for a product folder that is already known (a screen file in a designer's
    /// project lives outside the design system, so it cannot be found by walking up).
    static func sourceFiles(productFolder: URL?) -> [URL] {
        let manager = FileManager.default
        guard let productFile = productFolder?.appendingPathComponent("product.json"),
              let data = try? Data(contentsOf: productFile),
              let product = try? JSONDecoder().decode(JSONValue.self, from: data),
              let sources = product.value(at: ["icons"])?.arrayValue else { return [] }
        var root = productFile.deletingLastPathComponent()
        for _ in 0..<6 {
            if manager.fileExists(atPath: root.appendingPathComponent("foundation").path) { break }
            root = root.deletingLastPathComponent()
        }
        return sources.compactMap { $0.stringValue }
            .map { root.appendingPathComponent($0).appendingPathComponent("icons.json") }
            .filter { manager.fileExists(atPath: $0.path) }
    }

    /// The folder of the product a screen file belongs to: the nearest one above it with product.json.
    static func productFolder(forScreenFile path: String) -> URL? {
        var folder = URL(fileURLWithPath: path).deletingLastPathComponent()
        for _ in 0..<12 {
            if FileManager.default.fileExists(atPath: folder.appendingPathComponent("product.json").path) {
                return folder
            }
            folder = folder.deletingLastPathComponent()
        }
        return nil
    }

    /// Changes when any of the files changes, so a running Player reloads only when needed.
    static func stamp(_ files: [URL]) -> String {
        files.map { url -> String in
            let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
            let modified = (attributes?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0
            return "\(url.path)@\(modified)"
        }.joined(separator: "|")
    }
}

/// The product's own values for library components, from "<product>/overrides/components.json":
/// { "component": { "Sheet": { "radius": 32 }, ... } }. A node's own "overrides" win over these.
struct ComponentOverrides {
    var values: [String: [String: JSONValue]] = [:]

    static let none = ComponentOverrides()

    init() {}

    nonisolated(unsafe) private static var cache: [String: (stamp: Date, value: ComponentOverrides)] = [:]
    private static let cacheLock = NSLock()

    /// The product's overrides, read once and again only when overrides/components.json changes.
    static func of(_ productFolder: URL?) -> ComponentOverrides {
        guard let productFolder else { return .none }
        let path = productFolder.appendingPathComponent("overrides/components.json").path
        let stamp = ((try? FileManager.default.attributesOfItem(atPath: path))?[.modificationDate] as? Date) ?? .distantPast
        cacheLock.lock()
        defer { cacheLock.unlock() }
        if let hit = cache[path], hit.stamp == stamp { return hit.value }
        let value = ComponentOverrides(productFolder: productFolder)
        cache[path] = (stamp, value)
        return value
    }

    init(productFolder: URL?) {
        guard let productFolder,
              let data = try? Data(contentsOf: productFolder.appendingPathComponent("overrides/components.json")),
              let root = try? JSONDecoder().decode(JSONValue.self, from: data),
              let components = root.value(at: ["component"])?.objectValue else { return }
        for (name, entry) in components {
            values[name] = entry.objectValue ?? [:]
        }
    }

    func value(_ component: String, _ key: String, node: [String: JSONValue] = [:]) -> JSONValue? {
        node[key] ?? values[component]?[key]
    }

    func color(_ component: String, _ key: String, node: [String: JSONValue] = [:]) -> Color? {
        guard let name = value(component, key, node: node)?.stringValue else { return nil }
        if let color = resolveColor(.string(name)) { return color }
        return BrandColor.all.first { $0.name == name }?.color
    }

    func length(_ component: String, _ key: String, node: [String: JSONValue] = [:]) -> CGFloat? {
        value(component, key, node: node).map { resolveLength($0) }
    }
}

private struct PlayEmitKey: EnvironmentKey {
    static let defaultValue: ((String) -> Void)? = nil
}

/// While a flow is played, a tap on the view sends the event. Otherwise it does nothing.
struct TapEmit: ViewModifier {
    let event: String?
    @Environment(\.playEmit) private var emit

    func body(content: Content) -> some View {
        if let event, let emit {
            content
                .contentShape(Rectangle())
                .onTapGesture { emit(event) }
        } else {
            content
        }
    }
}

private struct SheetMinHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

private struct ComponentOverridesKey: EnvironmentKey {
    static let defaultValue = ComponentOverrides.none
}

private struct ProductFolderKey: EnvironmentKey {
    static let defaultValue: URL? = nil
}

private struct IconPackKey: EnvironmentKey {
    static let defaultValue = IconPack.empty
}

private struct IsSnapshotKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// True while a screen is drawn to an image off screen (ImageRenderer), which draws no
    /// scroll view: views that scroll draw their content directly instead.
    var isSnapshot: Bool {
        get { self[IsSnapshotKey.self] }
        set { self[IsSnapshotKey.self] = newValue }
    }

    /// Where the product's own files are; images are read from its "images" folder.
    var productFolder: URL? {
        get { self[ProductFolderKey.self] }
        set { self[ProductFolderKey.self] = newValue }
    }

    /// Set while a flow is being played: components call it with the event they emit.
    /// Nil when a screen is only being drawn.
    var playEmit: ((String) -> Void)? {
        get { self[PlayEmitKey.self] }
        set { self[PlayEmitKey.self] = newValue }
    }

    /// Set for a sheet placed with "y": the height from its top to the bottom of the screen.
    var sheetMinHeight: CGFloat {
        get { self[SheetMinHeightKey.self] }
        set { self[SheetMinHeightKey.self] = newValue }
    }

    var componentOverrides: ComponentOverrides {
        get { self[ComponentOverridesKey.self] }
        set { self[ComponentOverridesKey.self] = newValue }
    }

    var iconPack: IconPack {
        get { self[IconPackKey.self] }
        set { self[IconPackKey.self] = newValue }
    }
}

extension JSONValue {
    var doubleValue: Double? {
        if case .number(let value) = self { return value }
        return nil
    }
}

/// "container", a token name or "#rrggbb" -> something to paint with.
func resolveIconColor(_ value: String) -> AnyShapeStyle {
    if value == "container" { return AnyShapeStyle(.foreground) }
    if value.hasPrefix("#"), value.count == 7, let rgb = UInt32(value.dropFirst(), radix: 16) {
        return AnyShapeStyle(Color(
            .sRGB,
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255,
            opacity: 1
        ))
    }
    if let color = SemColor.all.first(where: { $0.name == value })?.color { return AnyShapeStyle(color) }
    if let color = BrandColor.all.first(where: { $0.name == value })?.color { return AnyShapeStyle(color) }
    // An unknown colour name must be easy to spot.
    return AnyShapeStyle(Color(.sRGB, red: 1, green: 0, blue: 1, opacity: 1))
}

struct IconLayerView: View {
    let layer: IconLayer
    let scale: CGFloat
    let transform: CGAffineTransform

    var body: some View {
        switch layer.paint {
        case .fill(let evenOdd):
            layer.path(transform)
                .fill(resolveIconColor(layer.color), style: FillStyle(eoFill: evenOdd))
                .opacity(layer.opacity)
        case .stroke(let width, let cap, let join, let miter):
            layer.path(transform)
                .stroke(resolveIconColor(layer.color), style: StrokeStyle(lineWidth: width * scale, lineCap: cap, lineJoin: join, miterLimit: miter))
                .opacity(layer.opacity)
        case .group(let layers):
            ZStack(alignment: .topLeading) {
                ForEach(Array(layers.indices), id: \.self) { index in
                    IconLayerView(layer: layers[index], scale: scale, transform: transform)
                }
            }
            .compositingGroup()
            .opacity(layer.opacity)
        }
    }
}

/// Draws an icon from the product's packs, fitted and centred in a square of `size` points
/// (or in a box `boxWidth` wide and `size` high).
/// An icon that is in no pack shows as a red dashed box.
struct IconView: View {
    let name: String
    let size: CGFloat
    var boxWidth: CGFloat? = nil
    @Environment(\.iconPack) private var pack

    var body: some View {
        let width = boxWidth ?? size
        if let icon = pack.icons[name] {
            let scale = min(width / icon.width, size / icon.height)
            let transform = CGAffineTransform(
                a: scale, b: 0, c: 0, d: scale,
                tx: (width - icon.width * scale) / 2,
                ty: (size - icon.height * scale) / 2
            )
            ZStack(alignment: .topLeading) {
                ForEach(Array(icon.layers.indices), id: \.self) { index in
                    IconLayerView(layer: icon.layers[index], scale: scale, transform: transform)
                }
            }
            .frame(width: width, height: size)
        } else {
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color.red, style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                .frame(width: width, height: size)
        }
    }
}
