import SwiftUI

// KinShield (Figma "Pyffe", PBk4F1PFus8LNKwIQgOMdf): the product's own components. KinShield is
// built on Headless; these are the parts its file adds (top bar, mascot bubble, cards, device
// avatars, the statistics chart, the AI field). Only screens of the product "kinshield" reach
// them, so a name here may match a component of another product. Measurements are in
// docs/notes/kinshield-screens.md. Colours and text styles come from the product's tokens.

enum KinShield {
    static let product = "kinshield"
    static let names: Set<String> = [
        "TopBar", "MascotBubble", "HeaderCard", "SingleCard", "DeviceAvatar", "DeviceAvatars",
        "IconBox", "Stat", "BarChart", "AlertItem", "AskBar",
    ]
    /// Components that put "tap" on one part themselves.
    static let ownsTap: Set<String> = ["TopBar", "AskBar"]

    static func applies(_ productFolder: URL?) -> Bool {
        productFolder?.lastPathComponent == product
    }

    static func color(_ name: String) -> Color {
        TokenStore.color(name) ?? SemColor.all.first { $0.name == name }?.color ?? .clear
    }

    static func style(_ name: String) -> TokenTextStyle {
        TokenStore.textStyle(name) ?? TextStyles.bodyM
    }
}

/// Text in a token text style at exactly the style's line height: one line cut with an ellipsis
/// ("lines": 1, the default), or wrapped onto whole lines ("lines": nil).
struct KSLine: View {
    let text: String
    let style: String
    var weight: Font.Weight = .regular
    var color = "sem.text.primary"
    var lines: Int? = 1

    var body: some View {
        let s = KinShield.style(style)
        if lines == 1 {
            Text(text)
                .font(.token(s.family, size: s.size).weight(weight))
                .tracking(s.tracking)
                .foregroundStyle(KinShield.color(color))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(height: s.lineHeight ?? s.size * 1.3)
        } else {
            Text(text)
                .tokenParagraph(s, weight: weight)
                .foregroundStyle(KinShield.color(color))
                .lineLimit(lines)
        }
    }
}

/// Figma's pair of soft shadows, black at 5%: raised (16 and 8), soft (8 down 6, and 2).
struct KSShadow: ViewModifier {
    let kind: String
    func body(content: Content) -> some View {
        switch kind {
        case "none":
            content
        case "soft":
            content
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 6)
                .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 0)
        default:
            content
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 0)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 0)
        }
    }
}

/// Draws a node with KinShield's own view.
struct KinShieldNode: View {
    let node: ScreenNode
    let context: RenderContext
    let path: String

    var body: some View {
        switch node.use {
        case "TopBar":
            KSTopBar(trailDot: context.bool(node.props, "trailDot")) {
                NodeList(nodes: node.slots["lead"] ?? [], context: context, path: path + "/lead")
            } trail: {
                NodeList(nodes: node.slots["trail"] ?? [], context: context, path: path + "/trail")
            }
        case "MascotBubble":
            KSMascotBubble(
                text: context.string(node.props, "text") ?? "",
                mascot: context.string(node.props, "mascot") ?? "mascot/protected",
                tone: context.string(node.props, "tone") ?? "glow"
            ) {
                NodeList(nodes: node.slots["action"] ?? [], context: context, path: path + "/action")
            }
        case "HeaderCard":
            KSHeaderCard(
                tone: context.string(node.props, "tone") ?? "info",
                side: node.props["paddingSide"].map { resolveLength(context.resolved($0)) } ?? 24,
                icon: context.string(node.props, "icon") ?? "ic-solid-shield-check",
                gap: node.props["gap"].map { resolveLength(context.resolved($0)) } ?? 32
            ) {
                NodeList(nodes: node.children, context: context, path: path)
            }
        case "SingleCard":
            KSSingleCard(
                padding: node.props["padding"].map { resolveLength(context.resolved($0)) } ?? 24,
                paddingVertical: node.props["paddingVertical"].map { resolveLength(context.resolved($0)) },
                gap: node.props["gap"].map { resolveLength(context.resolved($0)) } ?? 16,
                shadow: context.string(node.props, "shadow") ?? "raised",
                opacity: context.number(node.props, "opacity") ?? 0.8,
                hasAction: !(node.slots["action"] ?? []).isEmpty
            ) {
                NodeList(nodes: node.children, context: context, path: path)
            } action: {
                NodeList(nodes: node.slots["action"] ?? [], context: context, path: path + "/action")
            }
        case "DeviceAvatar":
            KSDeviceAvatar(
                initials: context.string(node.props, "initials") ?? "",
                size: CGFloat(context.number(node.props, "size") ?? 48),
                state: context.string(node.props, "state") ?? "safe",
                badge: context.string(node.props, "badge")
            )
        case "DeviceAvatars":
            KSDeviceAvatars(
                initials: (context.string(node.props, "initials") ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                more: context.string(node.props, "more"),
                size: CGFloat(context.number(node.props, "size") ?? 72)
            )
        case "IconBox":
            KSIconBox(icon: context.string(node.props, "icon") ?? "ic-solid-call", tone: context.string(node.props, "tone") ?? "brand")
        case "Stat":
            KSStat(
                label: context.string(node.props, "label") ?? "",
                value: context.string(node.props, "value") ?? "",
                unit: context.string(node.props, "unit"),
                layout: context.string(node.props, "layout") ?? "row",
                chevron: context.bool(node.props, "chevron", default: true)
            )
        case "BarChart":
            KSBarChart(
                values: (context.string(node.props, "values") ?? "").split(separator: ",").map { pair in
                    pair.split(separator: "/").map { Double($0.trimmingCharacters(in: .whitespaces)) ?? 0 }
                },
                labels: (context.string(node.props, "labels") ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                maximum: context.number(node.props, "max") ?? 300,
                tooltip: context.string(node.props, "tooltip"),
                tooltipAt: Int(context.number(node.props, "tooltipAt") ?? 0)
            )
        case "AlertItem":
            KSAlertItem(
                initials: context.string(node.props, "initials") ?? "",
                badge: context.string(node.props, "badge") ?? "ic-solid-call",
                title: context.string(node.props, "title") ?? "",
                time: context.string(node.props, "time") ?? "",
                device: context.string(node.props, "device") ?? "",
                message: context.string(node.props, "message") ?? ""
            )
        case "AskBar":
            KSAskBar(
                placeholder: context.string(node.props, "placeholder") ?? "Paste a link or message to check",
                value: context.string(node.props, "value"),
                event: node.events["tap"]
            )
        default:
            EmptyView()
        }
    }
}

/// .top nav/Default: the 40 status bar, then a 76 row (24 above, 12 below, 20 at the sides) with
/// the lead slot (the home tabs) and the trail slot (the settings button). "trailDot" puts the
/// critical 8 dot over the trail's top-right corner, 6 in.
struct KSTopBar<Lead: View, Trail: View>: View {
    let trailDot: Bool
    @ViewBuilder let lead: Lead
    @ViewBuilder let trail: Trail

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 40)
            HStack(spacing: 16) {
                lead
                Spacer(minLength: 0)
                trail
                    .overlay(alignment: .topTrailing) {
                        if trailDot {
                            Circle().fill(KinShield.color("sem.surface.critical-alt")).frame(width: 8, height: 8).padding(6)
                        }
                    }
            }
            .padding(EdgeInsets(top: 24, leading: 20, bottom: 12, trailing: 20))
        }
        .frame(maxWidth: .infinity)
    }
}

/// The mascot's bubble on the home screens (bubble_chat beside Pyffe-illus): the bubble (radius
/// 24, the corner towards the mascot 4) fills the row less the 100 mascot and 8 between, with 32
/// under it; the mascot sits at the bottom. Tone "glow": white with mint glows (its blue edge is
/// hidden in Figma), 16 / 20 inside. Tone "plain": white with two soft shadows, 16 inside. The action
/// slot (a Button) sits under the text, 8 apart.
struct KSMascotBubble<Action: View>: View {
    let text: String
    let mascot: String
    let tone: String
    @ViewBuilder let action: Action
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 24, bottomLeadingRadius: 24, bottomTrailingRadius: 4, topTrailingRadius: 24, style: .continuous)
        let style = KinShield.style("caption-l")
        HStack(alignment: .bottom, spacing: 8) {
            VStack(alignment: .leading, spacing: 8) {
                richText(text, style: style, boldColor: nil)
                    .tokenParagraph(style, weight: .regular)
                    .foregroundStyle(KinShield.color("sem.text.primary"))
                action
            }
            .padding(EdgeInsets(top: 16, leading: tone == "glow" ? 20 : 16, bottom: 16, trailing: tone == "glow" ? 20 : 16))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(KinShield.color("sem.surface.primary")))
            .modifier(KSBubbleShadow(glow: tone == "glow"))
            .padding(.bottom, 32)
            KSPicture(name: mascot, size: 100, inset: EdgeInsets(top: 8, leading: 5, bottom: 2, trailing: 5))
        }
        .frame(maxWidth: .infinity)
    }
}

private struct KSBubbleShadow: ViewModifier {
    let glow: Bool
    func body(content: Content) -> some View {
        if glow {
            let mint = Color(.sRGB, red: 0xb6 / 255, green: 0xf7 / 255, blue: 0xee / 255, opacity: 1)
            content
                .shadow(color: mint.opacity(0.10), radius: 8)
                .shadow(color: mint.opacity(0.20), radius: 4)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 6)
                .shadow(color: .black.opacity(0.05), radius: 1)
        } else {
            content
                .shadow(color: .black.opacity(0.05), radius: 6)
                .shadow(color: .black.opacity(0.05), radius: 3)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 6)
        }
    }
}

/// A product picture in a square box, with the picture inset as Figma places it (Pyffe-illus:
/// the 90 picture at 5, 8 of the 100 box).
struct KSPicture: View {
    let name: String
    let size: CGFloat
    var inset = EdgeInsets()
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        Group {
            if let image = loadProductImage(name, in: productFolder) {
                Image(uiImage: image).resizable().scaledToFit().padding(inset)
            } else {
                RoundedRectangle(cornerRadius: 2).stroke(Color.red, style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
            }
        }
        .frame(width: size, height: size)
    }
}

/// Pyffe_family_card and home_this_device: the big card at the top of home. White at 80%, a 1
/// sem.border.base edge, radius 24, 24 above and below and "paddingSide" at the sides (24; the
/// Family card's content sits 20 in), children 32 apart (gap). Behind the content, cut to the
/// card: a 509 x 367 ellipse at (-82, -184), blurred 48, in color.info.100 (tone "info") or
/// #fef5db (tone "warning"), fading from 90% to 50%; and a 168 white icon at 40% at (192, -10).
struct KSHeaderCard<Content: View>: View {
    let tone: String
    let side: CGFloat
    let icon: String
    let gap: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        let tint = tone == "warning" ? Color(.sRGB, red: 0xfe / 255, green: 0xf5 / 255, blue: 0xdb / 255, opacity: 1) : KinShield.color("color.info.100")
        VStack(alignment: .leading, spacing: gap) {
            content
        }
        .padding(.vertical, 24)
        .padding(.horizontal, side)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                shape.fill(Color.white.opacity(0.8))
                Ellipse()
                    .fill(LinearGradient(colors: [tint.opacity(0.9), tint.opacity(0.5)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 509, height: 367)
                    .blur(radius: 24)
                    .offset(x: -82, y: -184)
                IconView(name: icon, size: 168)
                    .foregroundStyle(KinShield.color("sem.icon.primary-ist"))
                    .opacity(0.4)
                    .offset(x: tone == "warning" ? 200 : 192, y: -10)
            }
            .clipShape(shape)
        }
        .overlay(shape.stroke(KinShield.color("sem.border.base"), lineWidth: 1))
        .modifier(KSShadow(kind: "raised"))
    }
}

/// KS_single_card: white at 80% ("opacity"), a 1 sem.border.base edge, radius 20, "padding" inside
/// (24; "paddingVertical" 20 for the compact cards), children "gap" apart (16), and the action
/// slot 32 under them. Shadow raised (16 and 8) or soft (8 down 6, and 2).
struct KSSingleCard<Content: View, Action: View>: View {
    let padding: CGFloat
    let paddingVertical: CGFloat?
    let gap: CGFloat
    let shadow: String
    let opacity: Double
    let hasAction: Bool
    @ViewBuilder let content: Content
    @ViewBuilder let action: Action

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        VStack(alignment: .leading, spacing: 32) {
            VStack(alignment: .leading, spacing: gap) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
            if hasAction { action.frame(maxWidth: .infinity) }
        }
        .padding(.horizontal, padding)
        .padding(.vertical, paddingVertical ?? padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(Color.white.opacity(opacity)))
        .overlay(shape.stroke(KinShield.color("sem.border.base"), lineWidth: 1))
        .modifier(KSShadow(kind: shadow))
    }
}

/// KS-device-ava. Size 72: a 2 white ring, initials body-l semibold. Size 48 (and smaller): a 1
/// ring, initials caption-l medium. State "safe": sem.surface.info with link-active initials;
/// "more": sem.surface.base, no ring, the count bold 16 secondary. "badge": an icon in a 24
/// sem.surface.info-alt circle with a 2 white ring, at the bottom right (28, 26 for size 48).
struct KSDeviceAvatar: View {
    let initials: String
    let size: CGFloat
    let state: String
    let badge: String?

    var body: some View {
        let big = size >= 72
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(KinShield.color(state == "more" ? "sem.surface.base" : "sem.surface.info"))
                .overlay(Circle().strokeBorder(state == "more" ? .clear : KinShield.color("sem.border.white"), lineWidth: big ? 2 : 1))
                .overlay(
                    Group {
                        if state == "more" {
                            KSLine(text: initials, style: "body-m", weight: .bold, color: "sem.text.secondary")
                        } else if big {
                            KSLine(text: initials, style: "body-l", weight: .semibold, color: "sem.text.link-active")
                        } else {
                            KSLine(text: initials, style: "caption-l", weight: .medium, color: "sem.text.link-active")
                        }
                    }
                )
                .frame(width: size, height: size)
            if let badge, !badge.isEmpty {
                Circle()
                    .fill(KinShield.color("sem.surface.info-alt"))
                    .overlay(Circle().strokeBorder(KinShield.color("sem.border.outer-primary"), lineWidth: 2))
                    .overlay(IconView(name: badge, size: 12).foregroundStyle(KinShield.color("sem.icon.primary-inv")))
                    .frame(width: 24, height: 24)
                    .offset(x: size - 20, y: size - 22)
            }
        }
        .frame(width: size, height: size, alignment: .topLeading)
    }
}

/// KS-device_perview: avatars overlapping by 24 (each over the one before), then "+N".
struct KSDeviceAvatars: View {
    let initials: [String]
    let more: String?
    let size: CGFloat

    var body: some View {
        HStack(spacing: -size / 3) {
            ForEach(Array(initials.enumerated()), id: \.offset) { _, text in
                KSDeviceAvatar(initials: text, size: size, state: "safe", badge: nil)
            }
            if let more, !more.isEmpty {
                KSDeviceAvatar(initials: more, size: size, state: "more", badge: nil)
            }
        }
    }
}

/// Pyffe-Icon-box, L 48: radius 12 with a 24 icon. Tone "brand": color.brand.50 with a 0.5
/// sem.border.brand edge, icon sem.icon.brand-active. Tone "neutral": sem.surface.tertiary with
/// white at 50% over it, a 0.5 sem.border.base edge, icon sem.icon.primary.
struct KSIconBox: View {
    let icon: String
    let tone: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        IconView(name: icon, size: 24)
            .foregroundStyle(KinShield.color(tone == "brand" ? "sem.icon.brand-active" : "sem.icon.primary"))
            .frame(width: 48, height: 48)
            .background(
                ZStack {
                    shape.fill(KinShield.color(tone == "brand" ? "color.brand.50" : "sem.surface.tertiary"))
                    if tone != "brand" { shape.fill(Color.white.opacity(0.5)) }
                }
            )
            .overlay(shape.stroke(KinShield.color(tone == "brand" ? "sem.border.brand" : "sem.border.base"), lineWidth: 0.5))
    }
}

/// A protection count. Layout "row" (pyfee_family_card_statistic): the label in 12 secondary
/// with a 12 info icon, under it the value in subheading-m medium and the unit in hint-m
/// tertiary 4 after it, a 16 chevron at the end. Layout "total" (overall_numbers): the value in
/// heading-xl medium, centred, the label under it 2 apart with a 16 info icon.
struct KSStat: View {
    let label: String
    let value: String
    let unit: String?
    let layout: String
    let chevron: Bool

    var body: some View {
        if layout == "total" {
            VStack(spacing: 2) {
                KSLine(text: value, style: "heading-xl", weight: .medium)
                HStack(spacing: 4) {
                    KSLine(text: label, style: "caption-s", color: "sem.text.secondary")
                    IconView(name: "ic-line-info-circle", size: 16).foregroundStyle(KinShield.color("sem.icon.secondary"))
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        KSLine(text: label, style: "caption-s", color: "sem.text.secondary")
                        IconView(name: "ic-line-info-circle", size: 12).foregroundStyle(KinShield.color("sem.icon.secondary"))
                    }
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        KSLine(text: value, style: "subheading-m", weight: .medium)
                        if let unit, !unit.isEmpty { KSLine(text: unit, style: "hint-m", color: "sem.text.tertiary") }
                    }
                }
                Spacer(minLength: 0)
                if chevron {
                    IconView(name: "ic-line-chevron-right", size: 16).foregroundStyle(KinShield.color("sem.icon.secondary"))
                }
            }
        }
    }
}

/// KinShield_statistic_chart, Week: 200 high. A 270 plot (the width less 12 and the 23 value
/// column): four lines 52 apart from 9 down and a dotted line down each column's middle, all 0.5
/// sem.border.base. One 14 bar per column, its top corners 2: calls (color.yellow.500) on top of
/// SMS (color.indigo.500), from "values" ("calls/sms" per column) against "max". The dates in
/// hint-m tertiary 12 under the plot; the values (max, 2/3, 1/3, 0) in caption-s tertiary on the
/// right. "tooltip" over column "tooltipAt" (1 = the first): a white box, radius 8, 12 / 12
/// inside... drawn as Figma's ds-tooltip Simple with its arrow down, its point 4 above the bar.
struct KSBarChart: View {
    let values: [[Double]]
    let labels: [String]
    let maximum: Double
    let tooltip: String?
    let tooltipAt: Int

    var body: some View {
        GeometryReader { geometry in
            let plotWidth = max(0, geometry.size.width - 35)
            let columns = max(values.count, labels.count, 1)
            let column = plotWidth / CGFloat(columns)
            let plotTop: CGFloat = 9
            let plotHeight: CGFloat = 156
            let line = KinShield.color("sem.border.base")
            ZStack(alignment: .topLeading) {
                ForEach(0..<4, id: \.self) { row in
                    Rectangle().fill(line).frame(width: plotWidth, height: 0.5).offset(y: plotTop + CGFloat(row) * 52)
                }
                ForEach(0..<columns, id: \.self) { index in
                    // Dotted in Figma's picture.
                    Path { path in
                        path.move(to: .zero)
                        path.addLine(to: CGPoint(x: 0, y: plotHeight))
                    }
                    .stroke(line, style: StrokeStyle(lineWidth: 0.5, dash: [2, 2]))
                    .frame(width: 0.5, height: plotHeight)
                    .offset(x: column * (CGFloat(index) + 0.5), y: plotTop)
                }
                ForEach(Array(values.enumerated()), id: \.offset) { index, pair in
                    let calls = pair.first ?? 0
                    let sms = pair.count > 1 ? pair[1] : 0
                    let scale = plotHeight / max(maximum, 1)
                    let callsHeight = CGFloat(calls) * scale
                    let smsHeight = CGFloat(sms) * scale
                    VStack(spacing: 0) {
                        Rectangle().fill(KinShield.color("color.yellow.500")).frame(height: callsHeight)
                        Rectangle().fill(KinShield.color("color.indigo.500")).frame(height: smsHeight)
                    }
                    .frame(width: 14)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 2, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 2))
                    .offset(x: column * (CGFloat(index) + 0.5) - 7, y: plotTop + plotHeight - callsHeight - smsHeight)
                }
                ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                    KSLine(text: label, style: "hint-m", color: "sem.text.tertiary")
                        .frame(width: column)
                        .offset(x: column * CGFloat(index), y: 177)
                }
                ForEach(0..<4, id: \.self) { row in
                    KSLine(text: Self.number(maximum * Double(3 - row) / 3), style: "caption-s", color: "sem.text.tertiary")
                        .offset(x: plotWidth + 12, y: CGFloat(row) * 52)
                }
                if let tooltip, !tooltip.isEmpty, tooltipAt >= 1, tooltipAt <= values.count {
                    let pair = values[tooltipAt - 1]
                    let barTop = plotTop + plotHeight - CGFloat(pair.reduce(0, +)) * plotHeight / max(maximum, 1)
                    // Hung from a zero-size point 4 above the bar's middle: custom alignment
                    // guides here would move every other layer of the ZStack instead.
                    Color.clear
                        .frame(width: 0, height: 0)
                        .overlay(alignment: .bottom) { KSTooltip(text: tooltip).fixedSize() }
                        .offset(x: column * (CGFloat(tooltipAt) - 0.5), y: barTop - 4)
                }
            }
            // Every part is placed by its offset from the chart's top-left corner.
            .frame(width: geometry.size.width, height: 200, alignment: .topLeading)
        }
        .frame(height: 200)
    }

    private static func number(_ value: Double) -> String {
        value.rounded() == value ? String(Int(value)) : String(format: "%.0f", value)
    }
}

/// ds-tooltip Simple: a white box (sem.surface.cont-secondary), radius 8, 6 / 12 inside, the text
/// in 10 secondary, with a 12 wide arrow under its middle; shadows 12 (down 8) and 2.
struct KSTooltip: View {
    let text: String

    var body: some View {
        VStack(spacing: 0) {
            KSLine(text: text, style: "hint-m", color: "sem.text.secondary")
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(KinShield.color("sem.surface.cont-secondary")))
            KSArrowDown()
                .fill(KinShield.color("sem.surface.cont-secondary"))
                .frame(width: 12, height: 6)
        }
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 8)
        .shadow(color: .black.opacity(0.05), radius: 1)
    }
}

private struct KSArrowDown: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// An alert on home (Pyffe-home-alert-card row): a 48 device avatar with its badge; the device
/// name in body-m; under it the time, "•" and the device in caption-s tertiary, 8 apart; a 16
/// chevron at the end. The message under the row, 8 apart, in body-m secondary.
struct KSAlertItem: View {
    let initials: String
    let badge: String
    let title: String
    let time: String
    let device: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 16) {
                KSDeviceAvatar(initials: initials, size: 48, state: "safe", badge: badge)
                VStack(alignment: .leading, spacing: 2) {
                    KSLine(text: title, style: "body-m")
                    HStack(spacing: 8) {
                        KSLine(text: time, style: "caption-s", color: "sem.text.tertiary").fixedSize()
                        KSLine(text: "•", style: "caption-s", color: "sem.text.tertiary").fixedSize()
                        KSLine(text: device, style: "caption-s", color: "sem.text.tertiary")
                    }
                }
                Spacer(minLength: 0)
                IconView(name: "ic-line-chevron-right", size: 16).foregroundStyle(KinShield.color("sem.icon.secondary"))
            }
            .frame(height: 48)
            if !message.isEmpty {
                KSLine(text: message, style: "body-m", color: "sem.text.secondary", lines: nil)
            }
        }
    }
}

/// bottom-AI, Input field: the dock at the bottom of home, 393 wide. A fade from clear to white
/// (with a brand tint in between, as Figma's two gradients make it), 12 / 20 / 20 inside the 88
/// row and the 20 home-indicator space under it. The field: 56 high, sem.surface.primary, a 2
/// sem.border.brand edge, radius 16, 12 / 16 inside, the placeholder in body-s tertiary.
struct KSAskBar: View {
    let placeholder: String
    let value: String?
    let event: String?

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        VStack(spacing: 0) {
            HStack {
                if let value, !value.isEmpty {
                    KSLine(text: value, style: "body-s")
                } else {
                    KSLine(text: placeholder, style: "body-s", color: "sem.text.tertiary")
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .frame(height: 56)
            .background(shape.fill(KinShield.color("sem.surface.primary")))
            .overlay(shape.strokeBorder(KinShield.color("sem.border.brand"), lineWidth: 2))
            .modifier(KSShadow(kind: "raised"))
            .modifier(TapEmit(event: event))
            .padding(EdgeInsets(top: 12, leading: 20, bottom: 20, trailing: 20))
            Color.clear.frame(height: 20)
        }
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                LinearGradient(colors: [KinShield.color("sem.surface.brand").opacity(0), KinShield.color("sem.surface.brand")], startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: [Color.white.opacity(0), Color.white], startPoint: .top, endPoint: .bottom)
            }
        )
    }
}

// MARK: - Headless components first needed by KinShield

/// ds-tabs, Type Pills: sem.surface.alpha, radius full, 4 inside; each item 32 high, 12 at the
/// sides, the selected one sem.surface.cont with shadows 4 (down 2) and 2. Labels caption-l:
/// semibold primary when selected, regular secondary otherwise. "width" shares the row equally;
/// without it each item hugs its label. "dots" lists the items with a critical 8 dot after the
/// label. Events tap1, tap2, ... per item.
struct DSTabs: View {
    let items: [String]
    let selected: Int
    let dots: Set<String>
    let width: CGFloat?
    let events: [String: String]

    var body: some View {
        let itemWidth = width.map { ($0 - 8) / CGFloat(max(items.count, 1)) }
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                let active = index + 1 == selected
                HStack(spacing: 6) {
                    KSLine(text: item, style: "caption-l", weight: active ? .semibold : .regular, color: active ? "sem.text.primary" : "sem.text.secondary").fixedSize()
                    if dots.contains(item) {
                        Circle().fill(KinShield.color("sem.surface.critical-alt")).frame(width: 8, height: 8)
                    }
                }
                .padding(.horizontal, 12)
                .frame(width: itemWidth, height: 32)
                .background {
                    if active {
                        Capsule().fill(KinShield.color("sem.surface.cont"))
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)
                            .shadow(color: .black.opacity(0.05), radius: 1)
                    }
                }
                .modifier(TapEmit(event: events["tap\(index + 1)"]))
            }
        }
        .padding(4)
        .background(Capsule().fill(KinShield.color("sem.surface.alpha")))
    }
}

/// ds-divider, Line, horizontal: a 0.5 sem.border.base line across. Like Figma's, it takes no
/// height in the layout (the line is a stroke on a 0-high frame).
struct DSDivider: View {
    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: 0)
            .frame(height: 0)
            .overlay(Rectangle().fill(KinShield.color("sem.border.base")).frame(height: 0.5))
    }
}

/// ds-callout, Neutral, no title: sem.surface.alpha, radius 8, 8 / 12 inside; a 20 icon
/// (secondary) and the text in caption-l primary, 8 apart.
struct DSCallout: View {
    let text: String
    let icon: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            IconView(name: icon, size: 20).foregroundStyle(KinShield.color("sem.icon.secondary"))
            KSLine(text: text, style: "caption-l", lines: nil)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(KinShield.color("sem.surface.alpha")))
    }
}
