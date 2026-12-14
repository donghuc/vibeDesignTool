import SwiftUI

/// The tokens of the product being drawn, read from the product's own folder at run time:
/// `<product folder>/generated/tokens-<appearance>.json` (light, or dark when the screen asks for
/// it and the product has that file), written by tools/token-generator. The
/// generated enums (SemColor, BrandColor, Spacing, Radius, TextStyles) ask here first and fall
/// back on the values compiled into them, so one Player draws any product and a token change
/// needs no rebuild. A product without that file draws with the compiled values.
nonisolated enum TokenStore {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var source: String?
    /// The appearance of the tokens in use ("light" or "dark"): pictures pick their dark version by it.
    nonisolated(unsafe) static var appearance = "light"
    nonisolated(unsafe) private static var stamp: Date?
    nonisolated(unsafe) private static var colorValues: [String: Color] = [:]
    nonisolated(unsafe) private static var numberValues: [String: [String: CGFloat]] = [:]
    nonisolated(unsafe) private static var styleValues: [String: TokenTextStyle] = [:]
    nonisolated(unsafe) private static var colorLists: [String: [(name: String, color: Color)]] = [:]
    nonisolated(unsafe) private static var numberLists: [String: [(name: String, value: CGFloat)]] = [:]
    nonisolated(unsafe) private static var styleList: [(name: String, style: TokenTextStyle)]?

    /// Call before a screen of this product is drawn. Reads the file again only when it is
    /// another product's or has changed on disk.
    static func use(productFolder: URL?, appearance: String = "light") {
        let generated = productFolder?.appendingPathComponent("generated")
        var url = generated?.appendingPathComponent("tokens-\(appearance).json")
        var used = appearance
        if let candidate = url, !FileManager.default.fileExists(atPath: candidate.path) {
            url = generated?.appendingPathComponent("tokens-light.json")
            used = "light"
        }
        lock.lock()
        self.appearance = used
        lock.unlock()
        let path = url?.path
        let modified = path.flatMap { (try? FileManager.default.attributesOfItem(atPath: $0))?[.modificationDate] as? Date }
        lock.lock()
        defer { lock.unlock() }
        if path == source && modified == stamp { return }
        source = path
        stamp = modified
        colorValues = [:]
        numberValues = [:]
        styleValues = [:]
        colorLists = [:]
        numberLists = [:]
        styleList = nil
        guard let url, let data = try? Data(contentsOf: url),
              let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return }
        for group in ["sem", "ramps", "comp", "palette"] {   // palette: primitive colours (color.yellow.500)
            for (name, value) in (root[group] as? [String: Any]) ?? [:] {
                if let text = value as? String, let color = parse(text) { colorValues[name] = color }
            }
        }
        for group in ["spacing", "radius"] {
            var values: [String: CGFloat] = [:]
            for (name, value) in (root[group] as? [String: Any]) ?? [:] {
                if let number = value as? NSNumber { values[name] = CGFloat(number.doubleValue) }
            }
            numberValues[group] = values
        }
        for (name, value) in (root["textStyles"] as? [String: Any]) ?? [:] {
            guard let entry = value as? [String: Any], let family = entry["family"] as? String,
                  let size = entry["size"] as? NSNumber else { continue }
            styleValues[name] = TokenTextStyle(
                family: family,
                size: CGFloat(size.doubleValue),
                lineHeight: (entry["lineHeight"] as? NSNumber).map { CGFloat($0.doubleValue) },
                tracking: CGFloat((entry["tracking"] as? NSNumber)?.doubleValue ?? 0),
                weight: (entry["weight"] as? NSNumber)?.intValue
            )
        }
    }

    static func color(_ name: String) -> Color? {
        lock.lock()
        defer { lock.unlock() }
        return colorValues[name]
    }

    static func number(_ group: String, _ name: String) -> CGFloat? {
        lock.lock()
        defer { lock.unlock() }
        return numberValues[group]?[name]
    }

    static func textStyle(_ name: String) -> TokenTextStyle? {
        lock.lock()
        defer { lock.unlock() }
        return styleValues[name]
    }

    /// Every colour of a group by token name: the compiled names with the product's values, then
    /// the names only the product has.
    static func colors(_ group: String, _ defaults: [(name: String, color: Color)]) -> [(name: String, color: Color)] {
        lock.lock()
        defer { lock.unlock() }
        if colorValues.isEmpty { return defaults }
        if let list = colorLists[group] { return list }
        let prefix = group == "sem" ? "sem." : "color."
        var list: [(name: String, color: Color)] = defaults.map { (name: $0.name, color: colorValues[$0.name] ?? $0.color) }
        let known = Set(defaults.map { $0.name })
        for name in colorValues.keys.sorted() where name.hasPrefix(prefix) && !known.contains(name) {
            if let color = colorValues[name] { list.append((name: name, color: color)) }
        }
        colorLists[group] = list
        return list
    }

    static func numbers(_ group: String, _ defaults: [(name: String, value: CGFloat)]) -> [(name: String, value: CGFloat)] {
        lock.lock()
        defer { lock.unlock() }
        guard let values = numberValues[group], !values.isEmpty else { return defaults }
        if let list = numberLists[group] { return list }
        var list: [(name: String, value: CGFloat)] = defaults.map { (name: $0.name, value: values[$0.name] ?? $0.value) }
        let known = Set(defaults.map { $0.name })
        for name in values.keys.sorted() where !known.contains(name) {
            if let value = values[name] { list.append((name: name, value: value)) }
        }
        numberLists[group] = list
        return list
    }

    static func textStyles(_ defaults: [(name: String, style: TokenTextStyle)]) -> [(name: String, style: TokenTextStyle)] {
        lock.lock()
        defer { lock.unlock() }
        if styleValues.isEmpty { return defaults }
        if let list = styleList { return list }
        var list: [(name: String, style: TokenTextStyle)] = defaults.map { (name: $0.name, style: styleValues[$0.name] ?? $0.style) }
        let known = Set(defaults.map { $0.name })
        for name in styleValues.keys.sorted() where !known.contains(name) {
            if let style = styleValues[name] { list.append((name: name, style: style)) }
        }
        styleList = list
        return list
    }

    /// "#rrggbb" or "#rrggbbaa".
    private static func parse(_ text: String) -> Color? {
        guard text.hasPrefix("#"), let value = UInt32(text.dropFirst(), radix: 16) else { return nil }
        if text.count == 9 {
            return Color(.sRGB, red: Double((value >> 24) & 0xFF) / 255, green: Double((value >> 16) & 0xFF) / 255,
                         blue: Double((value >> 8) & 0xFF) / 255, opacity: Double(value & 0xFF) / 255)
        }
        if text.count == 7 {
            return Color(.sRGB, red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255,
                         blue: Double(value & 0xFF) / 255, opacity: 1)
        }
        return nil
    }
}

extension Font {
    /// A text style's font. "system" (KChat's design system names the platform font so) and
    /// "SF Pro" draw with the system font; any other family is a bundled font, by name.
    static func token(_ family: String, size: CGFloat) -> Font {
        let name = family.lowercased()
        if name == "system" || name.hasPrefix("sf pro") || name == "-apple-system" {
            return .system(size: size)
        }
        return .custom(family, fixedSize: size)
    }
}
