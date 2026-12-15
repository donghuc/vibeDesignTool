// Reads a screen file (JSON) into a tree of nodes. Format: docs/formats.md; the validator is
// tools/vdt/vdt.mjs. (Started as spike S1; the folder name Spike/ is historical.)

import Foundation

enum JSONValue: Decodable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case array([JSONValue])
    case object([String: JSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode([JSONValue].self) {
            self = .array(value)
        } else {
            self = .object(try container.decode([String: JSONValue].self))
        }
    }

    var stringValue: String? {
        switch self {
        case .string(let value): return value
        case .number(let value):
            // Whole numbers print without ".0"; huge or odd values (1e19, nan) as they are: Int(...)
            // would crash the Player on them.
            return value.isFinite && value == value.rounded() && abs(value) < 1e15 ? String(Int(value)) : String(value)
        case .bool(let value): return value ? "true" : "false"
        default: return nil
        }
    }

    var arrayValue: [JSONValue]? {
        if case .array(let value) = self { return value }
        return nil
    }

    var objectValue: [String: JSONValue]? {
        if case .object(let value) = self { return value }
        return nil
    }

    /// Follows a dotted path such as "members.count" or "item.name".
    func value(at path: [String]) -> JSONValue? {
        guard let first = path.first else { return self }
        let rest = Array(path.dropFirst())
        switch self {
        case .object(let object):
            return object[first]?.value(at: rest)
        case .array(let array):
            if first == "count" { return .number(Double(array.count)) }
            if let index = Int(first), array.indices.contains(index) {
                return array[index].value(at: rest)
            }
            return nil
        default:
            return nil
        }
    }
}

struct ScreenNode: Identifiable {
    let id: String
    let use: String
    let each: String?
    /// A path in the data; the node is drawn only when the value there is true, a list with items,
    /// or text that is not empty. Nil: always drawn.
    let when: String?
    let props: [String: JSONValue]
    let children: [ScreenNode]
    let slots: [String: [ScreenNode]]
    /// Values the design changes on this one instance, for example a button's radius.
    let overrides: [String: JSONValue]
    /// Placement inside a "Free" node, in points from its top-left corner. Nil when not given.
    let x: CGFloat?
    let y: CGFloat?
    /// Placement inside a "Free" node from its bottom edge: the child's bottom sits this many
    /// points above it, whatever the child's height. Used instead of "y".
    let bottom: CGFloat?
    /// What the node sends: event name ("tap", "tapLead", "change"...) -> the name it emits.
    let events: [String: String]

    init?(json: JSONValue, fallbackID: String) {
        guard let object = json.objectValue, let use = object["use"]?.stringValue else { return nil }
        self.id = object["id"]?.stringValue ?? fallbackID
        self.use = use
        self.each = object["each"]?.stringValue
        self.when = object["when"]?.stringValue
        var props = object
        for key in ["id", "use", "each", "when", "children", "slots", "on", "overrides", "x", "y", "bottom"] { props[key] = nil }
        self.overrides = object["overrides"]?.objectValue ?? [:]
        var events: [String: String] = [:]
        for (name, action) in object["on"]?.objectValue ?? [:] {
            if let emitted = action.objectValue?["emit"]?.stringValue { events[name] = emitted }
        }
        self.events = events
        self.x = object["x"]?.doubleValue.map { CGFloat($0) }
        self.y = object["y"]?.doubleValue.map { CGFloat($0) }
        self.bottom = object["bottom"]?.doubleValue.map { CGFloat($0) }
        self.props = props
        let rawChildren = object["children"]?.arrayValue ?? []
        self.children = rawChildren.enumerated().compactMap { index, child in
            ScreenNode(json: child, fallbackID: "\(fallbackID).\(index)")
        }
        var slots: [String: [ScreenNode]] = [:]
        for (name, content) in object["slots"]?.objectValue ?? [:] {
            slots[name] = (content.arrayValue ?? []).enumerated().compactMap { index, child in
                ScreenNode(json: child, fallbackID: "\(fallbackID).\(name).\(index)")
            }
        }
        self.slots = slots
    }
}

struct ScreenFile {
    let screen: String
    let state: String
    let product: String
    let mode: String
    /// "light" on a dark screen: the status bar and the home indicator are drawn white.
    let systemBars: String?
    /// "ios" (the default) or "android": an Android screen draws Android's status bar itself.
    let platform: String
    /// "dark": the product's dark tokens (generated/tokens-dark.json), with white system bars.
    /// "light" otherwise. A serve request may set it for any screen ("appearance").
    var appearance: String
    let data: JSONValue
    let body: [ScreenNode]
    /// What sits behind the screen; see ScreenBackground. Nil for the base surface.
    let background: JSONValue?
    /// The product's icons. Empty until `load(path:)` or the caller fills it in.
    var icons = IconPack.empty
    /// The product's folder, for images. Nil until `load(path:)` or the caller fills it in.
    var productFolder: URL?

    /// Reads a screen file and the icon packs of its product.
    static func load(path: String) throws -> ScreenFile {
        var file = try ScreenFile(data: Data(contentsOf: URL(fileURLWithPath: path)))
        file.icons = IconPack(files: IconPack.sourceFiles(forScreenFile: path))
        file.productFolder = IconPack.productFolder(forScreenFile: path)
        TokenStore.use(productFolder: file.productFolder, appearance: file.appearance)
        return file
    }

    /// Icon names used by the screen that are in none of the product's packs.
    var missingIcons: [String] {
        var names = Set<String>()
        func visit(_ node: ScreenNode) {
            for (key, value) in node.props {
                let isIconProp = (node.use == "Icon" && key == "name") || key == "icon" || key.hasSuffix("Icon")
                if isIconProp, case .string(let name) = value, !name.isEmpty, !name.contains("{"), icons.icons[name] == nil {
                    names.insert(name)
                }
            }
            node.children.forEach(visit)
            node.slots.values.forEach { $0.forEach(visit) }
        }
        body.forEach(visit)
        return names.sorted()
    }

    init(data raw: Data) throws {
        let root = try JSONDecoder().decode(JSONValue.self, from: raw)
        guard let object = root.objectValue else {
            throw NSError(domain: "ScreenFile", code: 1, userInfo: [NSLocalizedDescriptionKey: "The file is not a JSON object."])
        }
        screen = object["screen"]?.stringValue ?? "untitled"
        state = object["state"]?.stringValue ?? "default"
        product = object["product"]?.stringValue ?? ""
        mode = object["mode"]?.stringValue ?? "system"
        systemBars = object["systemBars"]?.stringValue
        platform = object["platform"]?.stringValue ?? "ios"
        appearance = object["appearance"]?.stringValue ?? "light"
        data = object["data"] ?? .object([:])
        background = object["background"]
        body = (object["body"]?.arrayValue ?? []).enumerated().compactMap { index, node in
            ScreenNode(json: node, fallbackID: "node\(index)")
        }
    }
}

/// Values a node can read: the screen's sample data, plus the current item inside a repeat.
struct RenderContext {
    let data: JSONValue
    var item: JSONValue?

    /// Replaces {path} placeholders in a string.
    func text(_ template: String) -> String {
        var result = ""
        var rest = Substring(template)
        while let open = rest.firstIndex(of: "{"), let close = rest[open...].firstIndex(of: "}") {
            result.append(contentsOf: rest[..<open])
            let path = rest[rest.index(after: open)..<close].split(separator: ".").map(String.init)
            result.append(lookup(path)?.stringValue ?? "")
            rest = rest[rest.index(after: close)...]
        }
        result.append(contentsOf: rest)
        return result
    }

    func lookup(_ path: [String]) -> JSONValue? {
        if path.first == "item" {
            return item?.value(at: Array(path.dropFirst()))
        }
        return data.value(at: path)
    }

    func bool(_ props: [String: JSONValue], _ key: String, default fallback: Bool = false) -> Bool {
        if case .bool(let value)? = props[key] { return value }
        // One placeholder naming a true/false value in the data, for example "{chosen.english}".
        if case .string(let raw)? = props[key], raw.hasPrefix("{"), raw.hasSuffix("}") {
            let path = raw.dropFirst().dropLast().split(separator: ".").map(String.init)
            if case .bool(let value)? = lookup(path) { return value }
        }
        return fallback
    }

    /// A number, or one placeholder naming a number in the data ("{scroll}").
    func number(_ props: [String: JSONValue], _ key: String) -> Double? {
        if case .number(let value)? = props[key] { return value }
        if case .string(let raw)? = props[key], raw.hasPrefix("{"), raw.hasSuffix("}") {
            let path = raw.dropFirst().dropLast().split(separator: ".").map(String.init)
            if case .number(let value)? = lookup(path) { return value }
        }
        return nil
    }

    /// A value that is one placeholder ("{item.fill}") becomes the value it names; anything else is returned as it is.
    func resolved(_ value: JSONValue?) -> JSONValue? {
        if case .string(let raw)? = value, raw.hasPrefix("{"), raw.hasSuffix("}"), !raw.dropFirst().contains("{") {
            return lookup(raw.dropFirst().dropLast().split(separator: ".").map(String.init))
        }
        return value
    }

    /// Whether a node with "when" is drawn.
    func shows(_ node: ScreenNode) -> Bool {
        guard let when = node.when else { return true }
        switch lookup(when.split(separator: ".").map(String.init)) {
        case .bool(let value)?: return value
        case .array(let value)?: return !value.isEmpty
        case .string(let value)?: return !value.isEmpty
        case .number(let value)?: return value != 0
        default: return false
        }
    }

    func string(_ props: [String: JSONValue], _ key: String) -> String? {
        guard let raw = props[key]?.stringValue else { return nil }
        let value = text(raw)
        return value.isEmpty ? nil : value
    }
}

extension Double {
    /// A whole number from a screen file's number, never crashing on huge, infinite or NaN values,
    /// and kept within `range`.
    func clampedInt(_ range: ClosedRange<Int> = -1_000_000...1_000_000) -> Int {
        guard isFinite else { return range.lowerBound < 0 && range.upperBound > 0 ? 0 : range.lowerBound }
        return Int(Swift.max(Double(range.lowerBound), Swift.min(Double(range.upperBound), rounded())))
    }
}
