// Spike S1: draws a screen file with SwiftUI components.
// The component registry is the switch in NodeView. Unknown components fail loudly.
// Every node reports its frame on screen, so a tap can be matched to a node id.

import SwiftUI

/// Node id path -> frame in screen points.
struct NodeFrameKey: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

/// The scrolling, on-screen version.
struct ScreenView: View {
    let file: ScreenFile

    var body: some View {
        ScrollView {
            ScreenBody(file: file)
        }
        .background(SemColor.surfaceBase)
    }
}

/// A fixed-size version with no scroll view, for rendering to an image off screen.
struct SnapshotScreen: View {
    let file: ScreenFile

    var body: some View {
        ScreenBody(file: file)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(SemColor.surfaceBase)
    }
}

struct ScreenBody: View {
    let file: ScreenFile

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            NodeList(nodes: file.body, context: RenderContext(data: file.data, item: nil), path: "")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Renders sibling nodes, expanding any node that repeats over a list.
struct NodeList: View {
    let nodes: [ScreenNode]
    let context: RenderContext
    let path: String

    var body: some View {
        ForEach(expanded) { entry in
            NodeView(node: entry.node, context: entry.context, frameID: entry.id)
        }
    }

    private struct Entry: Identifiable {
        let id: String
        let node: ScreenNode
        let context: RenderContext
    }

    private var expanded: [Entry] {
        let prefix = path.isEmpty ? "" : path + "/"
        var result: [Entry] = []
        for node in nodes {
            if let each = node.each,
               let items = context.lookup(each.split(separator: ".").map(String.init))?.arrayValue {
                for (index, item) in items.enumerated() {
                    var itemContext = context
                    itemContext.item = item
                    result.append(Entry(id: "\(prefix)\(node.id)#\(index)", node: node, context: itemContext))
                }
            } else {
                result.append(Entry(id: prefix + node.id, node: node, context: context))
            }
        }
        return result
    }
}

struct NodeView: View {
    let node: ScreenNode
    let context: RenderContext
    let frameID: String

    var body: some View {
        content
            .background(
                GeometryReader { geometry in
                    Color.clear.preference(key: NodeFrameKey.self, value: [frameID: geometry.frame(in: .global)])
                }
            )
    }

    @ViewBuilder private var content: some View {
        switch node.use {
        case "Stack":
            StackPrimitive(node: node, context: context, path: frameID)
        case "Text":
            TextPrimitive(node: node, context: context)
        case "SectionHeading":
            SectionHeading(text: context.string(node.props, "text") ?? "")
        case "Badge":
            Badge(label: context.string(node.props, "label") ?? "", tone: context.string(node.props, "tone") ?? "safe")
        case "MemberCard":
            MemberCard(
                name: context.string(node.props, "name") ?? "",
                status: context.string(node.props, "status"),
                badge: context.string(node.props, "badge"),
                weather: context.string(node.props, "weather")
            )
        default:
            UnknownComponent(name: node.use)
        }
    }
}

/// Reads a token such as "spacing.16" or a literal number.
func resolveLength(_ value: JSONValue?) -> CGFloat {
    guard let value else { return 0 }
    if case .number(let number) = value { return CGFloat(number) }
    guard let text = value.stringValue else { return 0 }
    let parts = text.split(separator: ".").map(String.init)
    if parts.count == 2, parts[0] == "spacing" {
        return Spacing.all.first { $0.name == parts[1] }?.value ?? 0
    }
    if parts.count == 2, parts[0] == "radius" {
        return Radius.all.first { $0.name == parts[1] }?.value ?? 0
    }
    return 0
}

struct StackPrimitive: View {
    let node: ScreenNode
    let context: RenderContext
    let path: String

    var body: some View {
        let gap = resolveLength(node.props["gap"])
        let padding = resolveLength(node.props["padding"])
        Group {
            if node.props["axis"]?.stringValue == "horizontal" {
                HStack(alignment: .center, spacing: gap) {
                    NodeList(nodes: node.children, context: context, path: path)
                }
            } else {
                VStack(alignment: .leading, spacing: gap) {
                    NodeList(nodes: node.children, context: context, path: path)
                }
            }
        }
        .padding(padding)
    }
}

struct TextPrimitive: View {
    let node: ScreenNode
    let context: RenderContext

    var body: some View {
        let name = node.props["style"]?.stringValue ?? "body-m"
        let style = TextStyles.all.first { $0.name == name }?.style ?? TextStyles.bodyM
        Text(context.string(node.props, "text") ?? "")
            .tokenText(style, weight: .regular)
            .foregroundStyle(SemColor.textPrimary)
    }
}

struct UnknownComponent: View {
    let name: String

    var body: some View {
        Text("Unknown component: \(name)")
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(Color.red)
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.red, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            )
    }
}

extension View {
    /// Applies a text style from the tokens to single-line text: font, tracking and line box.
    func tokenText(_ style: TokenTextStyle, weight: Font.Weight) -> some View {
        self
            .font(.custom(style.family, fixedSize: style.size).weight(weight))
            .tracking(style.tracking)
            .lineLimit(1)
            .frame(height: style.lineHeight ?? style.size * 1.3)
    }
}
