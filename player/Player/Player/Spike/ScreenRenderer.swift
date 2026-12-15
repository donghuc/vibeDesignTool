// Spike S1: draws a screen file with SwiftUI components.
// The component registry is the switch in NodeView. Unknown components fail loudly.
// Every node reports its frame on screen, so a tap can be matched to a node id.

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Node id path -> frame in screen points.
struct NodeFrameKey: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

/// The on-screen version. Top-level sheets sit at the bottom; everything else scrolls behind them.
struct ScreenView: View {
    let file: ScreenFile
    /// Above 0, the content is drawn moved up by this much and sheets and overlays are left out.
    var scrollY: CGFloat = 0
    /// Set while a flow is played. The top bar then stays in place while the content scrolls
    /// under it; when a screen is only drawn, the bar is part of the content, as in Figma's frame.
    @Environment(\.playEmit) private var playEmit

    private var pinnedNav: ScreenNode? {
        guard playEmit != nil, startsWithNavTop else { return nil }
        return file.body.first { ScreenLayer.flow.holds($0) }
    }

    private var hasFlow: Bool {
        file.body.contains { ScreenLayer.flow.holds($0) }
    }

    private var startsWithNavTop: Bool {
        ["NavTop", "TopBar"].contains(file.body.first { ScreenLayer.flow.holds($0) }?.use ?? "")   // TopBar: KinShield's, with the 40 status bar in it
    }

    var body: some View {
        // The screen's own tokens (light or dark) before anything of it is drawn: a played flow
        // may move between screens of different appearances.
        let _ = TokenStore.use(productFolder: file.productFolder, appearance: file.appearance)
        ZStack(alignment: .bottom) {
            ScreenBody(file: file, layer: .free)
                .offset(y: -scrollY)
                .ignoresSafeArea()
            // A screen that starts with the top bar draws from the very top, as in Figma, where
            // the bar includes the status bar's 40 points. Other screens start below the status bar.
            // Only when the screen has content that flows: an empty scroll view would still lie
            // over the whole screen and take every touch meant for the layer under it (the
            // close button, Edit and the switch on place details; found in live play, 2026-12-07).
            if hasFlow {
                ScrollView {
                    ScreenBody(file: file, layer: .flow, hideLeadingNav: pinnedNav != nil)
                        .offset(y: -scrollY)
                }
                .ignoresSafeArea(edges: startsWithNavTop ? .top : [])
            }
            ScreenBody(file: file, layer: .freeOver)
                .offset(y: -scrollY)
                .ignoresSafeArea()
            if let nav = pinnedNav {
                // The bar itself, fixed at the top; its place in the content is kept empty.
                NodeView(node: nav, context: RenderContext(data: file.data, item: nil), frameID: nav.id)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)
            }
            if scrollY <= 0 {
                ScreenBody(file: file, layer: .sheets)
                ScreenBody(file: file, layer: .placedSheets)
                    .ignoresSafeArea()
                ScreenBody(file: file, layer: .overlays)
                    .ignoresSafeArea()
            }
        }
        .background(ScreenBackground(spec: file.background).ignoresSafeArea())
        // Android screens (KinShield): Android's status bar in place of the iOS one.
        .overlay(alignment: .top) {
            if file.platform == "android" {
                AndroidStatusBar(light: file.systemBars == "light" || file.appearance == "dark").ignoresSafeArea()
            }
        }
        .statusBarHidden(file.platform == "android")
        .ignoresSafeArea(edges: .bottom)
        // "systemBars": "light" — a dark screen asks for the white status bar and home indicator.
        .preferredColorScheme(file.systemBars == "light" || file.appearance == "dark" ? .dark : nil)
        .environment(\.iconPack, file.icons)
        .environment(\.productFolder, file.productFolder)
        .environment(\.componentOverrides, ComponentOverrides.of(file.productFolder))
        .environment(\.componentSystems, ComponentSystems.of(file.productFolder))
    }
}

/// A fixed-size version with no scroll view, for rendering to an image off screen.
struct SnapshotScreen: View {
    let file: ScreenFile

    var body: some View {
        let _ = TokenStore.use(productFolder: file.productFolder, appearance: file.appearance)
        ZStack(alignment: .bottom) {
            ScreenBody(file: file, layer: .free)
            // Hung from the top of a screen-sized layer: content taller than the screen runs off
            // the bottom. (A flexible frame grew to the content's height and was centred, so a
            // long screen's picture showed its middle; found on KinShield home, 2026-12-14.)
            Color.clear
                .overlay(alignment: .topLeading) {
                    ScreenBody(file: file, layer: .flow)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                }
            ScreenBody(file: file, layer: .freeOver)
            ScreenBody(file: file, layer: .sheets)
            ScreenBody(file: file, layer: .placedSheets)
            ScreenBody(file: file, layer: .overlays)
        }
        .clipped()
        .background(ScreenBackground(spec: file.background).ignoresSafeArea())
        // Android screens (KinShield): Android's status bar in place of the iOS one.
        .overlay(alignment: .top) {
            if file.platform == "android" {
                AndroidStatusBar(light: file.systemBars == "light" || file.appearance == "dark").ignoresSafeArea()
            }
        }
        .statusBarHidden(file.platform == "android")
        .environment(\.iconPack, file.icons)
        .environment(\.productFolder, file.productFolder)
        .environment(\.componentOverrides, ComponentOverrides.of(file.productFolder))
        .environment(\.componentSystems, ComponentSystems.of(file.productFolder))
        .environment(\.isSnapshot, true)
    }
}

/// What sits behind everything. A screen file may carry
/// "background": { "top": colour, "bottom": colour, "end": 0...1 }: a top-to-bottom fade that
/// reaches the bottom colour at "end" of the screen's height. Without it, the base surface.
struct ScreenBackground: View {
    let spec: JSONValue?

    var body: some View {
        if let object = spec?.objectValue, let top = Self.color(object["top"]) {
            let bottom = Self.color(object["bottom"]) ?? SemColor.surfaceBaseAlt
            let end: CGFloat = { if case .number(let n)? = object["end"] { return CGFloat(n) }; return 1 }()
            LinearGradient(
                stops: [.init(color: top, location: 0), .init(color: bottom, location: min(max(end, 0.01), 1))],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            SemColor.surfaceBase
        }
    }

    /// A semantic token, a ramp colour such as "color.brand.50", or a literal.
    private static func color(_ value: JSONValue?) -> Color? {
        if let color = resolveColor(value) { return color }
        guard let name = value?.stringValue else { return nil }
        return BrandColor.all.first { $0.name == name }?.color
    }
}

/// The top-level nodes of a screen fall into layers, drawn in this order.
enum ScreenLayer {
    /// "Free" nodes: fill the whole screen from the very top, behind everything.
    case free
    /// A Free node with "over": true: drawn over the flowing content instead of behind it, so
    /// what it holds (a button docked at the bottom) stays in view and takes its own touches.
    case freeOver
    /// Everything else that is not a sheet: stacked from the top, scrolling.
    case flow
    /// Sheets with no "y": sit at the bottom of the screen.
    case sheets
    /// Sheets with a "y": their top sits that many points from the top of the screen.
    case placedSheets
    /// Scrim, Modal, Snackbar and Keyboard: over everything, each filling the whole screen, in file order.
    case overlays

    static let overlayComponents: Set<String> = ["Scrim", "Modal", "Snackbar", "Keyboard", "Overlay", "SystemAlert"]

    static func isOver(_ node: ScreenNode) -> Bool {
        if case .bool(true)? = node.props["over"] { return true }
        return false
    }

    /// A Sheet of type Modal brings its own scrim and belongs with the overlays.
    static func isModalSheet(_ node: ScreenNode) -> Bool {
        node.use == "Sheet" && node.props["type"]?.stringValue == "Modal"
    }

    func holds(_ node: ScreenNode) -> Bool {
        switch self {
        case .free: return node.use == "Free" && !Self.isOver(node)
        case .freeOver: return node.use == "Free" && Self.isOver(node)
        case .overlays: return Self.overlayComponents.contains(node.use) || Self.isModalSheet(node)
        case .flow: return node.use != "Free" && node.use != "Sheet" && !Self.overlayComponents.contains(node.use)
        case .sheets: return node.use == "Sheet" && node.y == nil && !Self.isModalSheet(node)
        case .placedSheets: return node.use == "Sheet" && node.y != nil && !Self.isModalSheet(node)
        }
    }
}

struct ScreenBody: View {
    let file: ScreenFile
    let layer: ScreenLayer
    /// The flow layer leaves the place of a leading top bar empty (the bar is drawn fixed on top).
    var hideLeadingNav = false

    var body: some View {
        let context = RenderContext(data: file.data, item: nil)
        // A top-level node with "when" is left out when its value in the data says so.
        // A repeated node ("each") is filtered per item by NodeList, where "when" can name the item.
        let nodes = file.body.filter { layer.holds($0) && ($0.each != nil || context.shows($0)) }
        switch layer {
        case .free, .freeOver:
            ZStack(alignment: .topLeading) {
                NodeList(nodes: nodes, context: context, path: "")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        case .placedSheets:
            GeometryReader { proxy in
                Color.clear
                    .overlay(alignment: .top) {
                        ZStack(alignment: .top) {
                            ForEach(nodes) { node in
                                // A placed sheet always reaches the bottom of the screen, however short its content.
                                NodeView(node: node, context: context, frameID: node.id)
                                    .environment(\.sheetMinHeight, max(0, proxy.size.height - (node.y ?? 0)))
                                    .fixedSize(horizontal: false, vertical: true)
                                    .offset(y: node.y ?? 0)
                            }
                        }
                    }
            }
        case .overlays:
            ZStack {
                ForEach(nodes) { node in
                    // The transitions show only while a flow is played and a screen changes state
                    // in place; a drawn frame has no animation.
                    if node.use == "Snackbar" {
                        // Figma: the message's box ends 80 above the bottom of the screen (box 700 to
                        // 772 of 852), the same on all 13 finished frames that have one.
                        // While a flow is played the message leaves by itself: after 2 seconds (Hien,
                        // 2026-12-07), or 4 when it has a button to reach. No close icon: ds-snackbar
                        // has none (a lead icon and a text button only).
                        let button = context.string(node.props, "button")
                        PlayAutoHide(key: (context.string(node.props, "text") ?? "") + "|" + (button ?? ""), seconds: button == nil ? 2 : 4) {
                            NodeView(node: node, context: context, frameID: node.id)
                                .padding(.bottom, 80)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    } else if node.use == "Keyboard" {
                        NodeView(node: node, context: context, frameID: node.id)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                            .transition(.move(edge: .bottom))
                    } else {
                        // A dialog or a sheet brings itself in (see DSModal, DSModalSheet) and fades out.
                        NodeView(node: node, context: context, frameID: node.id)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .transition(.asymmetric(insertion: .identity, removal: .opacity))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .flow, .sheets:
            VStack(alignment: .leading, spacing: 0) {
                if hideLeadingNav, let first = nodes.first, first.use == "NavTop" {
                    NodeView(node: first, context: context, frameID: first.id).hidden()
                    NodeList(nodes: Array(nodes.dropFirst()), context: context, path: "")
                } else {
                    NodeList(nodes: nodes, context: context, path: "")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// A message that leaves by itself while a flow is played. A drawn frame keeps it. The count
/// starts again when the key changes: another message on the next state of the same screen.
struct PlayAutoHide<Content: View>: View {
    let key: String
    let seconds: Double
    @ViewBuilder let content: () -> Content
    @Environment(\.playEmit) private var playEmit
    @State private var hidden = false

    var body: some View {
        ZStack(alignment: .bottom) {
            if !hidden {
                content().transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .task(id: key) {
            guard playEmit != nil else { return }
            hidden = false
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.25)) { hidden = true }
        }
    }
}

/// Children placed by x and y from this node's top-left corner; later children on top.
struct FreePrimitive: View {
    let node: ScreenNode
    let context: RenderContext
    let path: String

    var body: some View {
        let width = resolveLength(node.props["width"])
        let height = resolveLength(node.props["height"])
        // The children sit in an overlay so that their sizes never change this node's size:
        // a map picture wider than the screen must not make the layer wider than the screen.
        Color.clear
            // A given size is exact; a missing one fills what the parent offers.
            .frame(width: width > 0 ? width : nil, height: height > 0 ? height : nil)
            .frame(
                maxWidth: width > 0 ? nil : .infinity,
                maxHeight: height > 0 ? nil : .infinity
            )
            .overlay(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    ForEach(node.children.filter { $0.bottom == nil && context.shows($0) }) { child in
                        NodeView(node: child, context: context, frameID: path + "/" + child.id)
                            .fixedSize()
                            .offset(x: child.x ?? 0, y: child.y ?? 0)
                    }
                }
                .fixedSize()
            }
            // Children placed from the bottom edge ("bottom"): they grow upwards.
            .overlay(alignment: .bottomLeading) {
                ZStack(alignment: .bottomLeading) {
                    ForEach(node.children.filter { $0.bottom != nil && context.shows($0) }) { child in
                        NodeView(node: child, context: context, frameID: path + "/" + child.id)
                            .fixedSize()
                            .offset(x: child.x ?? 0, y: -(child.bottom ?? 0))
                    }
                }
                .fixedSize()
            }
            .clipped()
    }
}

/// A picture from the product's "images" folder. A missing file shows as a labelled grey box.
struct ImagePrimitive: View {
    let node: ScreenNode
    let context: RenderContext
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        let width = resolveLength(node.props["width"])
        let height = resolveLength(node.props["height"])
        let name = context.string(node.props, "src")
        Group {
            #if canImport(UIKit)
            if let loaded = loadProductImage(name, in: productFolder) {
                Image(uiImage: loaded)
                    .resizable()
                    .scaledToFill()
            } else {
                missing(name)
            }
            #else
            missing(name)
            #endif
        }
        .frame(width: width > 0 ? width : nil, height: height > 0 ? height : nil)
        .clipShape(RoundedRectangle(cornerRadius: resolveLength(node.props["radius"])))
    }

    private func missing(_ name: String?) -> some View {
        SemColor.surfaceTertiary
            .overlay(
                Text("Missing image: \(name ?? "no name")")
                    .font(.system(size: 11))
                    .foregroundStyle(SemColor.textTertiary)
            )
    }
}

/// The system keyboard as a picture, full width.
struct KeyboardPicture: View {
    let name: String?
    let height: CGFloat
    @Environment(\.productFolder) private var productFolder
    /// While a flow is played the picture is left out: a focused field brings up the real keyboard.
    @Environment(\.playEmit) private var playEmit

    var body: some View {
        Group {
            #if canImport(UIKit)
            if playEmit != nil {
                Color.clear
            } else if let loaded = loadProductImage(name, in: productFolder) {
                Image(uiImage: loaded).resizable()
            } else {
                SemColor.surfaceTertiary
            }
            #else
            SemColor.surfaceTertiary
            #endif
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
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
                    guard itemContext.shows(node) else { continue }
                    result.append(Entry(id: "\(prefix)\(node.id)#\(index)", node: node, context: itemContext))
                }
            } else if context.shows(node) {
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
    @Environment(\.componentSystems) private var componentSystems
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        let kchat = componentSystems.contains(KChatMobile.system)
        let kinShield = KinShield.applies(productFolder) && KinShield.names.contains(node.use)
        Group {
            // A product's own component system draws its components; a name it does not build
            // goes to the shared views below. KinShield's own components come first for its screens.
            if kinShield {
                KinShieldNode(node: node, context: context, path: frameID)
            } else if kchat && KChatMobile.names.contains(node.use) {
                KChatMobileNode(node: node, context: context)
            } else {
                content
            }
        }
            // "tap" on the whole node, unless the component puts it on one part itself.
            .modifier(TapEmit(event: (kchat && KChatMobile.ownsTap.contains(node.use)) || (kinShield && KinShield.ownsTap.contains(node.use)) ? nil : node.events["tap"]))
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
        case "Free":
            FreePrimitive(node: node, context: context, path: frameID)
        case "Image":
            ImagePrimitive(node: node, context: context)
        case "Shape":
            // A plain filled rectangle or ellipse (foundation primitive; built 2026-12-09).
            let fill = resolveColor(context.resolved(node.props["fill"])) ?? Color.clear
            let width = resolveLength(context.resolved(node.props["width"]))
            let height = resolveLength(context.resolved(node.props["height"]))
            Group {
                if context.string(node.props, "kind") == "ellipse" {
                    Ellipse().fill(fill)
                } else {
                    RoundedRectangle(cornerRadius: resolveLength(context.resolved(node.props["radius"])), style: .continuous).fill(fill)
                }
            }
            .frame(width: width > 0 ? width : nil, height: height > 0 ? height : nil)
        case "Tabs":
            // Headless ds-tabs, Pills (first built for KinShield, 2026-12-14).
            DSTabs(
                items: (context.string(node.props, "items") ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                selected: Int(context.number(node.props, "selected") ?? 1),
                dots: Set((context.string(node.props, "dots") ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }),
                width: node.props["width"].map { resolveLength(context.resolved($0)) },
                events: node.events,
                size: context.string(node.props, "size") ?? "M",
                type: context.string(node.props, "type") ?? "Pills"
            )
        case "Divider":
            DSDivider()
        case "Link":
            DSLink(label: context.string(node.props, "label") ?? "", event: node.events["tap"])
        case "Callout":
            DSCallout(text: context.string(node.props, "text") ?? "", icon: context.string(node.props, "icon") ?? "ic-line-info-circle", style: context.string(node.props, "style") ?? "Neutral")
        case "MapPin":
            KSMapPin(
                initials: context.string(node.props, "initials") ?? "",
                image: context.string(node.props, "image"),
                status: context.string(node.props, "status"),
                nodeOverrides: node.overrides
            )
        case "AvatarLocation":
            DSAvatarLocation(
                initials: context.string(node.props, "initials") ?? "",
                image: context.string(node.props, "image")
            )
        case "Spacer":
            // With "size": a fixed gap of that many points. Without: takes the room that is left.
            if resolveLength(node.props["size"]) > 0 {
                Color.clear.frame(width: resolveLength(node.props["size"]), height: resolveLength(node.props["size"]))
            } else {
                Spacer(minLength: 0)
            }
        case "RawText":
            TextPrimitive(node: node, context: context)
        case "Icon":
            IconView(name: context.string(node.props, "name") ?? "", size: resolveLength(node.props["size"]) == 0 ? 24 : resolveLength(node.props["size"]))
                .foregroundStyle(resolveColor(node.props["color"]) ?? SemColor.iconPrimary)
        case "Text":
            DSText(
                text: context.string(node.props, "text") ?? "",
                style: resolveTextStyle(node.props["style"]) ?? TextStyles.bodyM,
                weight: resolveWeight(node.props["weight"]),
                align: node.props["align"]?.stringValue ?? "start",
                wrap: context.bool(node.props, "wrap"),
                nodeOverrides: node.overrides
            )
        case "SectionTitle":
            DSSectionTitle(title: context.string(node.props, "title") ?? "", size: context.string(node.props, "size"))
        case "Button":
            DSButton(
                type: context.string(node.props, "type") ?? "Primary",
                size: context.string(node.props, "size") ?? "M",
                label: context.string(node.props, "label"),
                iconOnly: context.bool(node.props, "iconOnly"),
                leadIcon: context.string(node.props, "leadIcon"),
                trailIcon: context.string(node.props, "trailIcon"),
                iconSizeOverride: node.overrides["iconSize"].map { resolveLength($0) },
                radiusOverride: node.overrides["radius"].map { resolveLength($0) },
                fullWidth: context.bool(node.props, "fullWidth"),
                opacityOverride: { () -> Double? in if case .number(let n)? = context.resolved(node.overrides["opacity"]) { return n }; return nil }(),
                fillOverride: resolveColor(context.resolved(node.overrides["fill"])),
                contentOverride: resolveColor(node.overrides["content"]),
                strokeOverride: resolveColor(node.overrides["stroke"])
            )
        case "Tooltip":
            DSTooltip(
                title: context.string(node.props, "title"),
                text: context.string(node.props, "text"),
                arrow: context.string(node.props, "arrow") ?? "down",
                arrowOffset: CGFloat(context.number(node.props, "arrowOffset") ?? 0),
                steps: { () -> Int in if case .number(let n)? = node.props["steps"] { return n.clampedInt(0...64) }; return 0 }(),
                step: { () -> Int in if case .number(let n)? = node.props["step"] { return n.clampedInt(0...64) }; return 1 }(),
                hasButtons: !(node.slots["buttons"] ?? []).isEmpty
            ) {
                NodeList(nodes: node.slots["buttons"] ?? [], context: context, path: frameID + "/buttons")
            }
        case "Overlay":
            FreePrimitive(node: node, context: context, path: frameID)
        case "InputVerify":
            DSInputVerify(
                value: context.string(node.props, "value") ?? "",
                length: { () -> Int in if case .number(let n)? = node.props["length"] { return n.clampedInt(0...64) }; return 6 }(),
                state: context.string(node.props, "state") ?? "Empty",
                focus: context.bool(node.props, "focus"),
                hint: context.string(node.props, "hint"),
                completeEvent: node.events["complete"],
                nodeOverrides: node.overrides
            )
        case "Badge":
            DSBadge(
                label: context.string(node.props, "label") ?? "",
                size: context.string(node.props, "size") ?? "M",
                nodeOverrides: node.overrides.mapValues { context.resolved($0) ?? $0 }
            )
        case "Avatar":
            DSAvatar(
                size: CGFloat(Double(context.string(node.props, "size") ?? "48") ?? 48),
                initials: context.string(node.props, "initials") ?? "",
                image: context.string(node.props, "image"),
                nodeOverrides: node.overrides
            )
        case "InputInline" where node.props["label"] != nil:
            DSInputLabeled(
                label: context.string(node.props, "label") ?? "",
                value: context.string(node.props, "value") ?? "",
                placeholder: context.string(node.props, "placeholder"),
                required: context.bool(node.props, "required"),
                focus: context.bool(node.props, "focus"),
                clear: context.bool(node.props, "clear"),
                disabled: context.bool(node.props, "disabled"),
                clearEvent: node.events["tapClear"],
                nodeOverrides: node.overrides
            )
        case "InputInline":
            DSInputInline(
                value: context.string(node.props, "value") ?? "",
                trailIcon: context.string(node.props, "trailIcon"),
                focus: context.bool(node.props, "focus"),
                clear: context.bool(node.props, "clear"),
                placeholder: context.string(node.props, "placeholder"),
                clearEvent: node.events["tapClear"],
                trailEvent: node.events["tapTrail"],
                nodeOverrides: node.overrides
            )
        case "ButtonDock":
            DSButtonDock(
                vertical: context.bool(node.props, "vertical"),
                gap: node.props["gap"].map { resolveLength($0) } ?? Spacing.s12,
                surface: context.bool(node.props, "surface")
            ) {
                NodeList(nodes: node.slots["buttons"] ?? [], context: context, path: frameID + "/buttons")
            }
        case "SearchBar":
            DSSearchBar(
                value: context.string(node.props, "value") ?? "",
                placeholder: context.string(node.props, "placeholder"),
                focus: context.bool(node.props, "focus"),
                clearEvent: node.events["tapClear"],
                submitEvent: node.events["submit"]
            )
        case "Keyboard":
            KeyboardPicture(name: context.string(node.props, "src"), height: resolveLength(node.props["height"]))
        case "AvatarImage":
            DSAvatarImage(
                image: context.string(node.props, "image"),
                width: resolveLength(node.props["width"]),
                height: resolveLength(node.props["height"])
            )
        case "Chip":
            DSChip(label: context.string(node.props, "label") ?? "", selected: context.string(node.props, "state") == "Selected")
        case "InputTextarea":
            DSInputTextarea(value: context.string(node.props, "value"), placeholder: context.string(node.props, "placeholder"))
        case "Radio":
            DSRadio(selected: context.bool(node.props, "selected"))
        case "Switch":
            DSSwitch(on: context.bool(node.props, "value"), fillOverride: resolveColor(context.resolved(node.overrides["fill"])), event: node.events["change"])
        case "Scrim":
            DSScrim()
        case "SystemAlert":
            DSSystemAlert(
                title: context.string(node.props, "title") ?? "",
                message: context.string(node.props, "message"),
                actions: (context.string(node.props, "actions") ?? "").components(separatedBy: "|"),
                vertical: context.bool(node.props, "vertical"),
                events: [node.events["tap1"], node.events["tap2"], node.events["tap3"]]
            )
        case "Modal" where context.string(node.props, "type") == "Loading":
            DSLoading()
        case "Modal":
            DSModal(
                type: context.string(node.props, "type") ?? "Dialog",
                text: context.string(node.props, "text"),
                scrimEvent: node.events["tapScrim"],
                buttonsVertical: context.bool(node.props, "buttonsVertical"),
                title: context.string(node.props, "title")
            ) {
                NodeList(nodes: node.children, context: context, path: frameID)
            } buttons: {
                NodeList(nodes: node.slots["buttons"] ?? [], context: context, path: frameID + "/buttons")
            }
        case "Snackbar":
            DSSnackbar(text: context.string(node.props, "text") ?? "", button: context.string(node.props, "button"), buttonEvent: node.events["tapButton"])
        case "Card":
            DSCard(
                style: context.string(node.props, "style") ?? "Shadow",
                gap: node.props["gap"].map { resolveLength($0) } ?? Spacing.s16,
                // An override may be one placeholder naming its value in the data.
                nodeOverrides: node.overrides.mapValues { context.resolved($0) ?? $0 }
            ) {
                NodeList(nodes: node.children, context: context, path: frameID)
            }
        case "NavTop":
            DSNavTop(
                title: context.string(node.props, "title") ?? "",
                subtitle: context.string(node.props, "subtitle"),
                statusBar: context.bool(node.props, "statusBar", default: true),
                leadIcon: context.bool(node.props, "lead", default: true) ? (context.string(node.props, "leadIcon") ?? "ic-line-chevron-left") : nil,
                leadEvent: node.events["tapLead"]
            ) {
                NodeList(nodes: node.slots["trail"] ?? [], context: context, path: frameID + "/trail")
            }
        case "ListItem":
            DSListItem(
                title: context.string(node.props, "title") ?? "",
                subtitle: context.string(node.props, "subtitle"),
                divider: context.bool(node.props, "divider"),
                type: context.string(node.props, "type") ?? "Default",
                checked: context.bool(node.props, "checked"),
                nodeOverrides: node.overrides
            ) {
                NodeList(nodes: node.slots["lead"] ?? [], context: context, path: frameID + "/lead")
            } trail: {
                NodeList(nodes: node.slots["trail"] ?? [], context: context, path: frameID + "/trail")
            }
        case "Sheet":
            if ScreenLayer.isModalSheet(node) {
                DSModalSheet(
                    title: context.string(node.props, "title"),
                    gap: node.props["gap"].map { resolveLength($0) } ?? Spacing.s12,
                    hasButtons: !(node.slots["buttons"] ?? []).isEmpty,
                    scrimEvent: node.events["tapScrim"],
                    fullScreen: context.string(node.props, "height") == "Full Screen",
                    leadIcon: context.string(node.props, "headerLead"),
                    leadEvent: node.events["tapLead"],
                    subtitle: context.string(node.props, "subtitle"),
                    largeTitle: context.string(node.props, "titleSize") == "M"
                ) {
                    NodeList(nodes: node.children, context: context, path: frameID)
                } buttons: {
                    NodeList(nodes: node.slots["buttons"] ?? [], context: context, path: frameID + "/buttons")
                }
            } else {
                DSSheet(
                    nodeOverrides: node.overrides,
                    hasHeader: !(node.slots["header"] ?? []).isEmpty,
                    scrollY: CGFloat(context.number(node.props, "scrollY") ?? 0)
                ) {
                    NodeList(nodes: node.slots["header"] ?? [], context: context, path: frameID + "/header")
                } content: {
                    NodeList(nodes: node.children, context: context, path: frameID)
                }
            }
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

/// "typography.heading-m" -> the generated text style.
func resolveTextStyle(_ value: JSONValue?) -> TokenTextStyle? {
    guard let text = value?.stringValue, text.hasPrefix("typography.") else { return nil }
    let name = String(text.dropFirst("typography.".count))
    return TextStyles.all.first { $0.name == name }?.style
}

/// "sem.text.primary" -> the generated colour. A literal "#rrggbb" is also read (freestyle and drift).
/// "sem.surface.primary@80": a token at a percentage (Figma: a variable colour at 80%), so a veil
/// or tint follows light and dark.
func resolveColor(_ value: JSONValue?) -> Color? {
    guard let text = value?.stringValue else { return nil }
    if let at = text.lastIndex(of: "@"), !text.hasPrefix("#"),
       let percent = Double(text[text.index(after: at)...]), percent >= 0, percent <= 100 {
        return resolveColor(.string(String(text[..<at])))?.opacity(percent / 100)
    }
    // "#rrggbbaa": a literal colour with its opacity (Figma: a colour at a percentage).
    if text.hasPrefix("#"), text.count == 9, let rgba = UInt32(text.dropFirst(), radix: 16) {
        return Color(
            .sRGB,
            red: Double((rgba >> 24) & 0xFF) / 255,
            green: Double((rgba >> 16) & 0xFF) / 255,
            blue: Double((rgba >> 8) & 0xFF) / 255,
            opacity: Double(rgba & 0xFF) / 255
        )
    }
    if text.hasPrefix("#"), text.count == 7, let rgb = UInt32(text.dropFirst(), radix: 16) {
        return Color(
            .sRGB,
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255,
            opacity: 1
        )
    }
    // Any other token of the product: comp.*, ramps, the primitive palette (color.yellow.500).
    return SemColor.all.first { $0.name == text }?.color ?? TokenStore.color(text)
}

func resolveWeight(_ value: JSONValue?) -> Font.Weight {
    switch value?.stringValue {
    case "medium": return .medium
    case "semibold": return .semibold
    case "bold": return .bold
    default: return .regular
    }
}

struct StackPrimitive: View {
    let node: ScreenNode
    let context: RenderContext
    let path: String
    @Environment(\.isSnapshot) private var isSnapshot

    var body: some View {
        let gap = resolveLength(node.props["gap"])
        let padding = resolveLength(node.props["padding"])
        let horizontal = node.props["axis"]?.stringValue == "horizontal"
        let align = node.props["align"]?.stringValue ?? "start"
        let width = resolveLength(node.props["width"])
        // Height and radius may each be one placeholder naming a number in the data.
        let height = resolveLength(context.resolved(node.props["height"]))
        let radius = resolveLength(context.resolved(node.props["radius"]))
        // "corners": "top" or "bottom" rounds only those two corners.
        let corners = node.props["corners"]?.stringValue ?? "all"
        let stretch = context.bool(node.props, "stretch")
        let scrolls = horizontal && context.bool(node.props, "scroll")
        let shadow = node.props["shadow"]?.stringValue ?? "none"
        Group {
            if horizontal && context.bool(node.props, "wrap") {
                FlowLayout(spacing: gap) {
                    NodeList(nodes: node.children, context: context, path: path)
                }
            } else if horizontal && scrolls && isSnapshot {
                // Off screen there is no scroll view to draw (ImageRenderer leaves it blank, so
                // KinShield's alert chips were missing from snapshots): the row at rest, from its
                // start, cut at the edge. minWidth 0, or the frame grows to the row.
                HStack(alignment: align == "start" ? .top : (align == "end" ? .bottom : .center), spacing: gap) {
                    NodeList(nodes: node.children, context: context, path: path)
                }
                .fixedSize()
                .padding(.leading, padding + resolveLength(node.props["paddingLeading"]))
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                .clipped()
            } else if horizontal && scrolls {
                // "scroll": true, a row that scrolls sideways (Figma: content running past the
                // frame's edge, such as the strip of chosen people). Its side padding scrolls with it.
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: align == "start" ? .top : (align == "end" ? .bottom : .center), spacing: gap) {
                        NodeList(nodes: node.children, context: context, path: path)
                    }
                    .padding(.leading, padding + resolveLength(node.props["paddingLeading"]))
                    .padding(.trailing, padding + resolveLength(node.props["paddingTrailing"]))
                }
            } else if horizontal {
                HStack(alignment: align == "start" ? .top : (align == "end" ? .bottom : .center), spacing: gap) {
                    NodeList(nodes: node.children, context: context, path: path)
                }
            } else if context.bool(node.props, "scroll") && height > 0 {
                // A vertical stack with "scroll" and a height: a list that scrolls inside a box
                // (Figma: rows running past a clipped frame), starting at its top.
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: align == "center" ? .center : (align == "end" ? .trailing : .leading), spacing: gap) {
                        NodeList(nodes: node.children, context: context, path: path)
                    }
                    .frame(maxWidth: .infinity, alignment: stackAlignment(horizontal: false, align: align))
                }
            } else {
                VStack(alignment: align == "center" ? .center : (align == "end" ? .trailing : .leading), spacing: gap) {
                    NodeList(nodes: node.children, context: context, path: path)
                }
            }
        }
        .padding(.vertical, padding)
        .padding(.horizontal, scrolls ? 0 : padding)
        // A padding may be one placeholder naming a number in the data ("{pad.top}").
        .padding(.top, resolveLength(context.resolved(node.props["paddingTop"])))
        .padding(.bottom, resolveLength(context.resolved(node.props["paddingBottom"])))
        .padding(.leading, scrolls ? 0 : resolveLength(node.props["paddingLeading"]))
        .padding(.trailing, scrolls ? 0 : resolveLength(node.props["paddingTrailing"]))
        .frame(width: width > 0 ? width : nil, height: height > 0 ? height : nil)
        .frame(maxWidth: stretch ? .infinity : nil, alignment: stackAlignment(horizontal: horizontal, align: align))
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: corners == "bottom" ? 0 : radius,
                bottomLeadingRadius: corners == "top" ? 0 : radius,
                bottomTrailingRadius: corners == "top" ? 0 : radius,
                topTrailingRadius: corners == "bottom" ? 0 : radius
            )
            .fill(resolveColor(context.resolved(node.props["background"])) ?? Color.clear)
            // "shadow": two soft black shadows at 5%, as KChat's cards and pills: "soft" 6 and 2,
            // "raised" 16 and 8 (Figma drop shadows, no offset).
            .shadow(color: Color.black.opacity(shadow == "none" ? 0 : 0.05), radius: shadow == "raised" ? 8 : 3)
            .shadow(color: Color.black.opacity(shadow == "none" ? 0 : 0.05), radius: shadow == "raised" ? 4 : 1)
        )
        // "clip": true cuts the children to the rounded shape (Figma: clip content), so white
        // rows in a rounded group keep the group's corners.
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: corners == "bottom" ? 0 : radius,
                bottomLeadingRadius: corners == "top" ? 0 : radius,
                bottomTrailingRadius: corners == "top" ? 0 : radius,
                topTrailingRadius: corners == "bottom" ? 0 : radius
            ),
            disabled: !context.bool(node.props, "clip")
        )
    }

    /// Where the content sits when the stack is wider than its content.
    private func stackAlignment(horizontal: Bool, align: String) -> Alignment {
        if horizontal { return .center }
        switch align {
        case "center": return .center
        case "end": return .trailing
        default: return .leading
        }
    }
}

struct TextPrimitive: View {
    let node: ScreenNode
    let context: RenderContext

    var body: some View {
        let style = resolveTextStyle(node.props["style"]) ?? TextStyles.bodyM
        let color = resolveColor(context.resolved(node.props["color"])) ?? SemColor.textPrimary
        // The weight may be one placeholder naming "regular", "medium", "semibold" or "bold" in the data.
        let weight = resolveWeight(context.resolved(node.props["weight"]))
        let label = richText(context.string(node.props, "text") ?? "", style: style, boldColor: resolveColor(context.resolved(node.props["boldColor"])), linkColor: resolveColor(context.resolved(node.props["linkColor"])))
        if context.bool(node.props, "wrap") {
            let align = node.props["align"]?.stringValue ?? "start"
            label
                .tokenParagraph(style, weight: weight)
                // "maxLines": the text is cut with an ellipsis after that many lines.
                .lineLimit(context.number(node.props, "maxLines").map { $0.clampedInt(1...1000) })
                .truncationMode(.tail)
                .multilineTextAlignment(align == "center" ? .center : (align == "end" ? .trailing : .leading))
                .frame(maxWidth: .infinity, alignment: align == "center" ? .center : (align == "end" ? .trailing : .leading))
                .foregroundStyle(color)
        } else {
            label
                .tokenText(style, weight: weight)
                .foregroundStyle(color)
        }
    }
}

/// "**...**" marks a semibold part inside a line (Figma: one text with two styles), in its own
/// colour when one is given.
/// "[[...]]" marks a part in the link colour with the weight unchanged (Figma: the legal line on
/// the Welcome screen, where the two links are green and regular).
func richText(_ raw: String, style: TokenTextStyle, boldColor: Color?, linkColor: Color? = nil) -> Text {
    guard raw.contains("**") || raw.contains("[[") else { return Text(raw) }
    var result = Text("")
    for (index, part) in raw.components(separatedBy: "**").enumerated() {
        var rest = Substring(part)
        var pieces: [(String, Bool)] = []
        while let open = rest.range(of: "[["), let close = rest[open.upperBound...].range(of: "]]") {
            pieces.append((String(rest[..<open.lowerBound]), false))
            pieces.append((String(rest[open.upperBound..<close.lowerBound]), true))
            rest = rest[close.upperBound...]
        }
        pieces.append((String(rest), false))
        for (text, isLink) in pieces where !text.isEmpty {
            var piece = Text(text)
            // A colour set first is the one that stays, so a link that is also semibold takes
            // the link colour.
            if isLink, let linkColor { piece = piece.foregroundColor(linkColor) }
            if index % 2 == 1 {
                piece = piece.font(.token(style.family, size: style.size).weight(.semibold))
                if let boldColor, !(isLink && linkColor != nil) { piece = piece.foregroundColor(boldColor) }
            }
            result = result + piece
        }
    }
    return result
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
            .font(.token(style.family, size: style.size).weight(weight))
            .tracking(style.tracking)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .modifier(WholePointWidth())
            .frame(height: style.lineHeight ?? style.size * 1.3)
    }

    /// The same for text that wraps: the space between lines makes up the token's line height.
    func tokenParagraph(_ style: TokenTextStyle, weight: Font.Weight) -> some View {
        let lineHeight = style.lineHeight ?? style.size * 1.3
        let extra = max(0, lineHeight - naturalLineHeight(family: style.family, size: style.size))
        return self
            .font(.token(style.family, size: style.size).weight(weight))
            .tracking(style.tracking)
            .lineSpacing(extra)
            .padding(.vertical, extra / 2)
            .fixedSize(horizontal: false, vertical: true)
            .modifier(WholeLines(lineHeight: lineHeight))
    }
}

/// A wrapped text comes out a fraction of a point taller than its lines (24.15 for one line of
/// 24). Figma's box is exactly lines x line height; this rounds the height to that.
struct WholeLinesLayout: Layout {
    let lineHeight: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let subview = subviews.first else { return .zero }
        let size = subview.sizeThatFits(proposal)
        guard lineHeight > 0 else { return size }
        return CGSize(width: size.width, height: max(1, (size.height / lineHeight).rounded()) * lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(
            at: CGPoint(x: bounds.minX, y: bounds.midY),
            anchor: .leading,
            proposal: ProposedViewSize(width: bounds.width, height: nil)
        )
    }
}

struct WholeLines: ViewModifier {
    let lineHeight: CGFloat

    func body(content: Content) -> some View {
        WholeLinesLayout(lineHeight: lineHeight) { content }
    }
}

/// Figma sizes a hugging text box to whole points, rounding the width up. Doing the same
/// keeps everything after a text in the same place as in Figma (a third of a point per text
/// otherwise adds up along a row).
struct WholePointWidthLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let subview = subviews.first else { return .zero }
        let size = subview.sizeThatFits(proposal)
        return CGSize(width: size.width.rounded(.up), height: size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: nil, height: bounds.height))
    }
}

struct WholePointWidth: ViewModifier {
    func body(content: Content) -> some View {
        WholePointWidthLayout { content }
    }
}

/// The font's own line height, which SwiftUI uses for each line of wrapped text.
func naturalLineHeight(family: String, size: CGFloat) -> CGFloat {
    #if canImport(UIKit)
    if let font = UIFont(name: family, size: size) { return font.lineHeight }
    let descriptor = UIFontDescriptor(fontAttributes: [.family: family])
    return UIFont(descriptor: descriptor, size: size).lineHeight
    #else
    return size * 1.3
    #endif
}

extension View {
    /// Clips to the shape unless disabled (a stack's "clip" prop).
    @ViewBuilder func clipShape<S: Shape>(_ shape: S, disabled: Bool) -> some View {
        if disabled { self } else { self.clipShape(shape) }
    }
}

/// Android's status bar as Figma's u-status-bar (Platform=Android) draws it: 40 high, the time
/// "9:30" in 14 at (24, 10), and at x 323 a 46 x 17 group: wifi (faint), signal, a half-full
/// battery. Black, or white over a dark screen ("systemBars": "light").
struct AndroidStatusBar: View {
    let light: Bool

    var body: some View {
        let ink = light ? Color.white : Color.black
        ZStack(alignment: .topLeading) {
            Text("9:30").font(.system(size: 14)).foregroundStyle(ink).offset(x: 24, y: 10)
            Canvas { g, _ in
                var wifi = Path()
                wifi.move(to: CGPoint(x: 8.5, y: 1.42))
                wifi.addCurve(to: CGPoint(x: 0, y: 5.24), control1: CGPoint(x: 5.1, y: 1.42), control2: CGPoint(x: 2.125, y: 2.9))
                wifi.addLine(to: CGPoint(x: 8.5, y: 15.58))
                wifi.addLine(to: CGPoint(x: 17, y: 5.24))
                wifi.addCurve(to: CGPoint(x: 8.5, y: 1.42), control1: CGPoint(x: 14.875, y: 2.9), control2: CGPoint(x: 11.9, y: 1.42))
                g.fill(wifi, with: .color(ink.opacity(0.1)))
                var signal = Path()
                signal.move(to: CGPoint(x: 31.58, y: 1.42))
                signal.addLine(to: CGPoint(x: 17.42, y: 15.58))
                signal.addLine(to: CGPoint(x: 31.58, y: 15.58))
                signal.closeSubpath()
                g.fill(signal, with: .color(ink))
                g.fill(Path(CGRect(x: 40.5, y: 1, width: 3, height: 1.5)), with: .color(ink.opacity(0.3)))
                g.fill(Path(roundedRect: CGRect(x: 38, y: 2.5, width: 8, height: 13.5), cornerRadius: 1), with: .color(ink.opacity(0.3)))
                g.fill(Path(roundedRect: CGRect(x: 38, y: 9, width: 8, height: 7), cornerRadius: 1), with: .color(ink))
            }
            .frame(width: 46, height: 17)
            .offset(x: 323, y: 13)
        }
        .frame(width: 393, height: 40, alignment: .topLeading)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .allowsHitTesting(false)
    }
}
