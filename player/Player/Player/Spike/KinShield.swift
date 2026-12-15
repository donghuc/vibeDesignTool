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
        "PageSheet", "MascotTitle", "ChatBubble", "ScanResult", "RiskGauge", "StatusGlow",
        "FilterChip", "PlanPrice", "PromoCard", "QuoteBox", "BulletList", "TextField", "Rings", "ChatColumn", "StepDots", "SelectCard", "PermissionRow", "DeviceRow", "MiniStat", "Toast", "Dialog", "ChoiceCard", "Stars", "TagChip", "CallAlert", "ProgressRing", "Step",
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
            KSTopBar(trailDot: context.bool(node.props, "trailDot"), title: context.string(node.props, "title"), hasCenter: !(node.slots["center"] ?? []).isEmpty) {
                NodeList(nodes: node.slots["lead"] ?? [], context: context, path: path + "/lead")
            } center: {
                NodeList(nodes: node.slots["center"] ?? [], context: context, path: path + "/center")
            } trail: {
                NodeList(nodes: node.slots["trail"] ?? [], context: context, path: path + "/trail")
            }
        case "MascotBubble":
            KSMascotBubble(
                text: context.string(node.props, "text") ?? "",
                mascot: context.string(node.props, "mascot") ?? "mascot/protected",
                tone: context.string(node.props, "tone") ?? "glow",
                eyebrow: context.string(node.props, "eyebrow"),
                chevron: context.bool(node.props, "chevron"),
                icon: context.string(node.props, "icon"),
                iconColor: context.string(node.props, "iconColor") ?? "sem.icon.success"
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
        case "PromoCard":
            KSPromoCard(eyebrow: context.string(node.props, "eyebrow"), icon: context.string(node.props, "icon") ?? "ic-solid-discount", title: context.string(node.props, "title") ?? "") {
                NodeList(nodes: node.slots["action"] ?? [], context: context, path: path + "/action")
            }
        case "SingleCard":
            KSSingleCard(
                padding: node.props["padding"].map { resolveLength(context.resolved($0)) } ?? 24,
                paddingVertical: node.props["paddingVertical"].map { resolveLength(context.resolved($0)) },
                paddingTop: node.props["paddingTop"].map { resolveLength(context.resolved($0)) },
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
                size: Self.size(context, node, 48),
                state: context.string(node.props, "state") ?? "safe",
                badge: context.string(node.props, "badge")
            )
        case "DeviceRow":
            KSDeviceRow(
                initials: context.string(node.props, "initials") ?? "",
                name: context.string(node.props, "name") ?? "",
                status: context.string(node.props, "status") ?? "",
                state: context.string(node.props, "state") ?? "safe",
                tag: context.string(node.props, "tag"),
                event: node.events["remove"]
            )
        case "MiniStat":
            KSMiniStat(icon: context.string(node.props, "icon") ?? "ic-solid-call", tone: context.string(node.props, "tone") ?? "yellow", value: context.string(node.props, "value") ?? "", label: context.string(node.props, "label") ?? "")
        case "Toast":
            KSToast(text: context.string(node.props, "text") ?? "", mascot: context.string(node.props, "mascot") ?? "mascot/check", tone: context.string(node.props, "tone") ?? "success")
        case "Step":
            KSStep(number: context.string(node.props, "number") ?? "", text: context.string(node.props, "text") ?? "", note: context.string(node.props, "note")) {
                NodeList(nodes: node.children, context: context, path: path)
            }
        case "ProgressRing":
            KSProgressRing(value: context.number(node.props, "value") ?? 0)
        case "CallAlert":
            KSCallAlert(eyebrow: context.string(node.props, "eyebrow") ?? "Detected by KinShield", title: context.string(node.props, "title") ?? "", note: context.string(node.props, "note") ?? "", mascot: context.string(node.props, "mascot") ?? "mascot/high-risk")
        case "Dialog":
            KSDialog(title: context.string(node.props, "title") ?? "", text: context.string(node.props, "text") ?? "", picture: context.string(node.props, "picture"), center: context.bool(node.props, "center"),
                     icon: context.string(node.props, "icon"), bullets: (context.string(node.props, "bullets") ?? "").split(separator: "\n").map(String.init)) {
                NodeList(nodes: node.slots["buttons"] ?? [], context: context, path: path + "/buttons")
            }
        case "ChoiceCard":
            KSChoiceCard(title: context.string(node.props, "title") ?? "", note: context.string(node.props, "note"), initials: context.string(node.props, "initials"), selected: context.bool(node.props, "selected"), disabled: context.bool(node.props, "disabled"),
                         icon: context.string(node.props, "icon"), subtitle: context.string(node.props, "subtitle"), card: context.bool(node.props, "card", default: true))
        case "Stars":
            KSStars(value: Int(context.number(node.props, "value") ?? 0))
        case "TagChip":
            KSTagChip(label: context.string(node.props, "label") ?? "", selected: context.bool(node.props, "selected"), small: context.string(node.props, "size") == "XS")
        case "DeviceAvatars":
            KSDeviceAvatars(
                initials: (context.string(node.props, "initials") ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                more: context.string(node.props, "more"),
                size: Self.size(context, node, 72),
                state: context.string(node.props, "state") ?? "safe"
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
                message: context.string(node.props, "message") ?? "",
                chevron: context.bool(node.props, "chevron", default: true)
            )
            // "dim": the faded sample behind a locked card (Figma blurs it).
            .opacity(context.bool(node.props, "dim") ? 0.15 : 1)
        case "PlanPrice":
            KSPlanPrice(
                price: context.string(node.props, "price") ?? "",
                perMonth: context.string(node.props, "perMonth"),
                was: context.string(node.props, "was"),
                save: context.string(node.props, "save")
            )
        case "FilterChip":
            KSFilterChip(
                label: context.string(node.props, "label") ?? "",
                initials: context.string(node.props, "initials"),
                selected: context.bool(node.props, "selected")
            )
        case "AskBar":
            KSAskBar(
                placeholder: context.string(node.props, "placeholder") ?? "Paste a link or message to check",
                value: context.string(node.props, "value"),
                state: context.string(node.props, "state") ?? "home",
                hint: context.string(node.props, "hint"),
                link: context.string(node.props, "link"),
                keyboard: context.bool(node.props, "keyboard"),
                error: context.bool(node.props, "error"),
                event: node.events["tap"],
                sendEvent: node.events["send"],
                linkEvent: node.events["link"]
            )
        case "ChatColumn":
            KSChatColumn(height: node.props["height"].map { resolveLength(context.resolved($0)) } ?? 628) {
                NodeList(nodes: node.children, context: context, path: path)
            }
        case "PageSheet":
            KSPageSheet(
                top: node.props["top"].map { resolveLength(context.resolved($0)) } ?? 80,
                mascot: context.string(node.props, "mascot"),
                bottomInset: node.props["bottomInset"].map { resolveLength(context.resolved($0)) } ?? 0,
                backdrop: context.bool(node.props, "backdrop", default: true),
                alignTop: context.string(node.props, "align") == "top"
            ) {
                NodeList(nodes: node.children, context: context, path: path)
            } bottom: {
                NodeList(nodes: node.slots["bottom"] ?? [], context: context, path: path + "/bottom")
            }
        case "MascotTitle":
            KSMascotTitle(title: context.string(node.props, "title") ?? "", mascot: context.string(node.props, "mascot") ?? "mascot/investigating", size: context.string(node.props, "size") ?? "M")
        case "QuoteBox":
            KSQuoteBox(title: context.string(node.props, "title"), text: context.string(node.props, "text") ?? "")
        case "BulletList":
            KSBulletList(items: Self.lines(context.string(node.props, "items")), checks: context.string(node.props, "marker") == "check")
        case "StepDots":
            KSStepDots(count: Int(context.number(node.props, "count") ?? 2), current: Int(context.number(node.props, "current") ?? 1))
        case "SelectCard":
            KSSelectCard(picture: context.string(node.props, "picture") ?? "", title: context.string(node.props, "title") ?? "", subtitle: context.string(node.props, "subtitle") ?? "", selected: context.bool(node.props, "selected"))
        case "PermissionRow":
            KSPermissionRow(title: context.string(node.props, "title") ?? "", subtitle: context.string(node.props, "subtitle") ?? "", enabled: context.bool(node.props, "enabled"), event: node.events["enable"])
        case "TextField":
            KSTextField(
                label: context.string(node.props, "label"),
                required: context.bool(node.props, "required"),
                placeholder: context.string(node.props, "placeholder") ?? "",
                value: context.string(node.props, "value"),
                focus: context.bool(node.props, "focus"),
                leadIcon: context.string(node.props, "leadIcon"),
                select: context.bool(node.props, "select"),
                hint: context.string(node.props, "hint"),
                prefix: context.string(node.props, "prefix"),
                error: context.bool(node.props, "error")
            )
        case "Rings":
            KSRings()
        case "ChatBubble":
            KSChatBubble(
                role: context.string(node.props, "role") ?? "app",
                text: context.string(node.props, "text") ?? "",
                mascot: context.string(node.props, "mascot"),
                hasContent: !node.children.isEmpty,
                textColor: context.string(node.props, "textColor"),
                full: context.bool(node.props, "full"),
                failed: context.string(node.props, "failed"),
                failIcon: context.string(node.props, "failIcon") ?? "ic-solid-alert-circle",
                retry: context.string(node.props, "retry")
            ) {
                NodeList(nodes: node.children, context: context, path: path)
            }
        case "ScanResult":
            KSScanResult(
                state: context.string(node.props, "state") ?? "risk",
                title: context.string(node.props, "title") ?? "",
                score: context.string(node.props, "score") ?? "",
                listTitle: context.string(node.props, "listTitle"),
                findings: Self.lines(context.string(node.props, "findings")),
                steps: Self.lines(context.string(node.props, "steps")),
                nextTitle: context.string(node.props, "nextTitle") ?? "What can you do next",
                next: context.string(node.props, "next")
            ) {
                NodeList(nodes: node.slots["action"] ?? [], context: context, path: path + "/action")
            }
        case "RiskGauge":
            KSRiskGauge(
                verdict: context.string(node.props, "verdict") ?? "risk",
                score: context.number(node.props, "score"),
                title: context.string(node.props, "title") ?? "",
                label: context.string(node.props, "label") ?? "Risk Score",
                model: context.string(node.props, "model")
            )
        case "StatusGlow":
            KSStatusGlow(verdict: context.string(node.props, "verdict") ?? "risk")
        default:
            EmptyView()
        }
    }

    /// A size given as an enum ("56") or a number (56).
    private static func size(_ context: RenderContext, _ node: ScreenNode, _ fallback: CGFloat) -> CGFloat {
        if let number = context.number(node.props, "size") { return CGFloat(number) }
        if let text = context.string(node.props, "size"), let number = Double(text) { return CGFloat(number) }
        return fallback
    }

    /// A list prop: one item per line.
    private static func lines(_ text: String?) -> [String] {
        (text ?? "").split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }
}

/// .top nav/Default: the 40 status bar, then a 76 row (24 above, 12 below, 20 at the sides) with
/// the lead slot (the home tabs) and the trail slot (the settings button). "trailDot" puts the
/// critical 8 dot over the trail's top-right corner, 6 in.
struct KSTopBar<Lead: View, Center: View, Trail: View>: View {
    let trailDot: Bool
    /// kinshield-header-title, S, left: after the lead, in body-m semibold (the Alert screen).
    var title: String? = nil
    /// The center slot (family management's family chip) sits in the middle of the bar.
    var hasCenter = false
    @ViewBuilder let lead: Lead
    @ViewBuilder let center: Center
    @ViewBuilder let trail: Trail

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 40)
            HStack(spacing: 16) {
                lead
                if let title, !title.isEmpty { KSLine(text: title, style: "body-m", weight: .semibold) }
                Spacer(minLength: 0)
                trail
                    .overlay(alignment: .topTrailing) {
                        if trailDot {
                            Circle().fill(KinShield.color("sem.surface.critical-alt")).frame(width: 8, height: 8).padding(6)
                        }
                    }
            }
            .padding(EdgeInsets(top: 24, leading: 20, bottom: 12, trailing: 20))
            .overlay(alignment: .center) {
                if hasCenter { center.padding(.top, 12) }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// The mascot's bubble on the home screens (bubble_chat beside Pyffe-illus): the bubble (radius
/// 24, the corner towards the mascot 4) fills the row less the 100 mascot and 8 between, with 32
/// under it; the mascot sits at the bottom. Tone "glow": white with mint glows (its blue edge is
/// hidden in Figma), 16 / 20 inside. Tone "plain": white with two soft shadows, 16 inside. The action
/// slot (a Button) sits under the text, 8 apart. With an "eyebrow" (the plan reminders: "Your
/// plan ends on ..."), it goes above the text in caption-s secondary, 2 apart; "chevron" puts a
/// 16 chevron at the end, centred.
struct KSMascotBubble<Action: View>: View {
    let text: String
    let mascot: String
    let tone: String
    var eyebrow: String? = nil
    var chevron = false
    /// A 16 icon before the text, 4 apart (the model update: done in green, failed in red).
    var icon: String? = nil
    var iconColor = "sem.icon.success"
    @ViewBuilder let action: Action
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 24, bottomLeadingRadius: 24, bottomTrailingRadius: 4, topTrailingRadius: 24, style: .continuous)
        let style = KinShield.style("caption-l")
        HStack(alignment: .bottom, spacing: 8) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        if let eyebrow, !eyebrow.isEmpty {
                            KSLine(text: eyebrow, style: "caption-s", color: "sem.text.secondary")
                        }
                        HStack(spacing: 4) {
                            if let icon, !icon.isEmpty {
                                IconView(name: icon, size: 16).foregroundStyle(KinShield.color(iconColor))
                            }
                            richText(text, style: style, boldColor: nil)
                                .tokenParagraph(style, weight: .regular)
                                .foregroundStyle(KinShield.color("sem.text.primary"))
                        }
                    }
                    action
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if chevron {
                    IconView(name: "ic-line-chevron-right", size: 16).foregroundStyle(KinShield.color("sem.icon.primary"))
                }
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
/// card: a 509 x 367 ellipse at (-82, -184), blurred 48, in color.info.100 (tone "info"),
/// #fef5db ("warning") or sem.surface.critical ("critical", the member whose plan has expired),
/// fading from 90% to 50%; and a 168 white icon at 40% at (192, -10), or (200, -10) for the
/// warning and critical icons.
struct KSHeaderCard<Content: View>: View {
    let tone: String
    let side: CGFloat
    let icon: String
    let gap: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        let tint: Color = {
            switch tone {
            case "warning": return Color(.sRGB, red: 0xfe / 255, green: 0xf5 / 255, blue: 0xdb / 255, opacity: 1)
            case "critical": return KinShield.color("sem.surface.critical")
            default: return KinShield.color("color.info.100")
            }
        }()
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
                    .offset(x: tone == "info" ? 192 : 200, y: -10)
            }
            // Pinned to the card's size before clipping (minWidth 0: a frame with only a max
            // grows to its child), or the 509 ellipse widens the clip past the card's right edge.
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .topLeading)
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
    /// The top alone, when it differs (16 on the settings cards, under their section title).
    var paddingTop: CGFloat? = nil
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
        .padding(.top, paddingTop ?? paddingVertical ?? padding)
        .padding(.bottom, paddingVertical ?? padding)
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
        let big = size >= 56
        let tone = Self.tone(state)
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(KinShield.color(state == "more" ? "sem.surface.base" : tone.fill))
                .overlay(Circle().strokeBorder(state == "more" ? .clear : KinShield.color("sem.border.white"), lineWidth: big ? 2 : 1))
                .overlay(
                    Group {
                        if state == "more" {
                            KSLine(text: initials, style: size <= 24 ? "hint-m" : "body-m", weight: .bold, color: "sem.text.secondary")
                        } else if big {
                            KSLine(text: initials, style: "body-l", weight: size >= 72 ? .semibold : .medium, color: tone.text)
                        } else if size <= 24 {
                            KSLine(text: initials, style: "hint-m", weight: .semibold, color: tone.text)
                        } else {
                            KSLine(text: initials, style: "caption-l", weight: .medium, color: tone.text)
                        }
                    }
                )
                .frame(width: size, height: size)
            if let badge = badge ?? tone.badge, !badge.isEmpty {
                Circle()
                    .fill(KinShield.color(tone.badgeFill))
                    .overlay(Circle().strokeBorder(KinShield.color("sem.border.outer-primary"), lineWidth: 2))
                    .overlay(IconView(name: badge, size: 12).foregroundStyle(KinShield.color("sem.icon.primary-inv")))
                    .frame(width: 24, height: 24)
                    .offset(x: size - 20, y: size - 22)
            }
        }
        .frame(width: size, height: size, alignment: .topLeading)
    }

    /// Pyffe-device-ava states: safe (info), critical (not protected: critical surface and text,
    /// a red alert-circle badge), warning (needs action: warning surface and text, an amber
    /// alert-triangle badge).
    static func tone(_ state: String) -> (fill: String, text: String, badge: String?, badgeFill: String) {
        switch state {
        case "critical": return ("sem.surface.critical", "sem.text.critical", "ic-solid-alert-circle", "sem.surface.critical-alt")
        case "warning": return ("sem.surface.warning", "sem.text.warning", "ic-solid-alert-triangle", "sem.surface.warning-alt")
        default: return ("sem.surface.info", "sem.text.link-active", nil, "sem.surface.info-alt")
        }
    }
}

/// KS-device_perview: avatars overlapping by 24 (each over the one before), then "+N".
struct KSDeviceAvatars: View {
    let initials: [String]
    let more: String?
    let size: CGFloat
    /// Every avatar's state: safe, or critical (the family whose plan expired).
    var state = "safe"

    var body: some View {
        HStack(spacing: size == 56 ? -16 : -size / 3) {
            ForEach(Array(initials.enumerated()), id: \.offset) { _, text in
                KSDeviceAvatar(initials: text, size: size, state: state, badge: nil)
            }
            if let more, !more.isEmpty {
                KSDeviceAvatar(initials: more, size: size, state: "more", badge: nil)
            }
        }
    }
}

/// Pyffe-Icon-box, L 48: radius 12 with a 24 icon. Tone "brand": color.brand.50 with a 0.5
/// sem.border.brand edge, icon sem.icon.brand-active. Tone "neutral": sem.surface.tertiary with
/// white at 50% over it, a 0.5 sem.border.base edge, icon sem.icon.primary. Tone "critical"
/// (delete account): sem.surface.critical, a 0.5 sem.border.critical edge, icon sem.icon.critical.
struct KSIconBox: View {
    let icon: String
    let tone: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        let critical = tone == "critical"
        IconView(name: icon, size: 24)
            .foregroundStyle(KinShield.color(tone == "brand" ? "sem.icon.brand-active" : (critical ? "sem.icon.critical" : "sem.icon.primary")))
            .frame(width: 48, height: 48)
            .background(
                ZStack {
                    shape.fill(KinShield.color(tone == "brand" ? "color.brand.50" : (critical ? "sem.surface.critical" : "sem.surface.tertiary")))
                    if tone == "neutral" { shape.fill(Color.white.opacity(0.5)) }
                }
            )
            .overlay(shape.stroke(KinShield.color(tone == "brand" ? "sem.border.brand" : (critical ? "sem.border.critical" : "sem.border.base")), lineWidth: 0.5))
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
        if layout == "start" {
            // overall_numbers, Select device=Yes: the total at the start (statistics page).
            VStack(alignment: .leading, spacing: 2) {
                KSLine(text: value, style: "heading-xl", weight: .medium)
                KSLine(text: label, style: "caption-s", color: "sem.text.secondary")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else if layout == "total" {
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
/// chevron at the end ("chevron": false leaves it out; an empty "device" leaves out the dot and the
/// device). The message under the row, 8 apart, in body-m secondary.
struct KSAlertItem: View {
    let initials: String
    let badge: String
    let title: String
    let time: String
    let device: String
    let message: String
    var chevron = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 16) {
                KSDeviceAvatar(initials: initials, size: 48, state: "safe", badge: badge)
                VStack(alignment: .leading, spacing: 2) {
                    KSLine(text: title, style: "body-m")
                    HStack(spacing: 8) {
                        KSLine(text: time, style: "caption-s", color: "sem.text.tertiary").fixedSize()
                        if !device.isEmpty {
                            KSLine(text: "•", style: "caption-s", color: "sem.text.tertiary").fixedSize()
                            KSLine(text: device, style: "caption-s", color: "sem.text.tertiary")
                        }
                    }
                }
                Spacer(minLength: 0)
                if chevron {
                    IconView(name: "ic-line-chevron-right", size: 16).foregroundStyle(KinShield.color("sem.icon.secondary"))
                }
            }
            .frame(height: 48)
            if !message.isEmpty {
                KSLine(text: message, style: "body-m", color: "sem.text.secondary", lines: nil)
            }
        }
    }
}

/// bottom-AI: the AI field docked at the bottom, 393 wide, on a fade from clear to white (with a
/// brand tint in between, as Figma's two gradients make it). 12 / 20 / 20 around the field, then
/// the 20 home-indicator space, or the 336 keyboard ("keyboard": true; left out while a flow is
/// played, when the real keyboard comes up). The field (Pyffe-input-inline): sem.surface.primary,
/// radius 16, 12 / 16 inside, shadows 16 and 8, the text in body-s. States:
/// - "home": a 2 sem.border.brand edge, 56 high, no send button.
/// - "idle": no edge, a disabled send button (Secondary M, arrow up at 30%) in a 56 box at the end.
/// - "focus": the brand edge and the caret, the send button, and under the text (8 apart) the
///   hint ("200/200", caption-s tertiary) and the link ("Upgrade", caption-s semibold
///   sem.text.brand, underlined), 8 apart.
struct KSAskBar: View {
    let placeholder: String
    let value: String?
    let state: String
    let hint: String?
    let link: String?
    let keyboard: Bool
    /// Over the character limit: a sem.border.critical edge, the count in sem.text.critical and the
    /// send button off.
    var error = false
    let event: String?
    let sendEvent: String?
    let linkEvent: String?

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        let edge = state == "home" || state == "focus"
        let send = state != "home"
        // Focused with text to send: the send button turns on (sem.surface.brand, a white arrow).
        let sendOn = state == "focus" && !(value ?? "").isEmpty && !error
        VStack(spacing: 0) {
            ZStack(alignment: .bottomTrailing) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 0) {
                        if state == "focus" && (value ?? "").isEmpty {
                            Rectangle().fill(KinShield.color("sem.border.brand")).frame(width: 2, height: 22)
                        }
                        if let value, !value.isEmpty {
                            // A long message wraps; the field shows its last five lines with the
                            // caret after the end, cut at the top as Figma crops it.
                            let style = KinShield.style("body-s")
                            let line = style.lineHeight ?? style.size * 1.3
                            Color.clear
                                .frame(height: min(5, max(1, ceil(Double(value.count) / 44))) * line)
                                .frame(maxWidth: .infinity)
                                .overlay(alignment: .bottomLeading) {
                                    (Text(value) + Text(state == "focus" ? "|" : "").foregroundColor(KinShield.color("sem.border.brand")))
                                        .tokenParagraph(style, weight: .regular)
                                        .foregroundStyle(KinShield.color("sem.text.primary"))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .clipped()
                        } else {
                            KSLine(text: placeholder, style: "body-s", color: "sem.text.tertiary")
                        }
                        Spacer(minLength: 0)
                    }
                    if state == "focus", hint != nil || link != nil {
                        HStack(spacing: 8) {
                            if let hint { KSLine(text: hint, style: "caption-s", color: error ? "sem.text.critical" : "sem.text.tertiary").fixedSize() }
                            if let link {
                                KSLine(text: link, style: "caption-s", weight: .semibold, color: "sem.text.brand")
                                    .underline()
                                    .fixedSize()
                                    .modifier(TapEmit(event: linkEvent))
                            }
                        }
                    }
                }
                .padding(.vertical, 12)
                .padding(.leading, 16)
                .padding(.trailing, send ? 56 : 16)
                .frame(minHeight: 56)
                .modifier(TapEmit(event: event))
                if send {
                    IconView(name: "ic-line-arrow-up", size: 24)
                        .foregroundStyle(KinShield.color(sendOn ? "sem.icon.primary-ist" : "sem.icon.primary"))
                        .opacity(sendOn ? 1 : 0.3)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(KinShield.color(sendOn ? "sem.surface.brand" : "comp.button.secondary.fill")))
                        .padding(8)
                        .modifier(TapEmit(event: sendEvent))
                }
            }
            .background(shape.fill(KinShield.color("sem.surface.primary")))
            .overlay(shape.strokeBorder(error ? KinShield.color("sem.border.critical") : (edge ? KinShield.color("sem.border.brand") : .clear), lineWidth: 2))
            .modifier(KSShadow(kind: "raised"))
            .padding(EdgeInsets(top: 12, leading: 20, bottom: 20, trailing: 20))
            if keyboard {
                KeyboardPicture(name: "system/keyboard-alphabetic", height: 336)
            } else {
                Color.clear.frame(height: 20)
            }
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

/// KS-sheet: the chat, the paywall and other sheets over the screen. The whole 393 x 852 frame
/// is the scrim (sem.surface.scrim over black, as Figma's frames show it); from "top" down (80;
/// the paywall's Hug sheet 113) the sheet. "mascot": a 120 picture at x 40, 93 above the sheet's
/// top and behind its edge (paywall, login, verify, family setup). The sheet:
/// sem.surface.base, radius 32 at the top, shadows 6 (up 4) and 2; a mint glow (#b6f7ee at 20%,
/// 509 x 367 at -58, -234, blurred 100) behind its content; the 20 handle (52 x 4,
/// sem.surface.alpha-bolder). Children stack 24 apart with 20 / 20 / 32 around them; when they
/// are taller than the room, the newest (the bottom) shows, as a chat scrolled to its end. The
/// bottom slot (an AskBar) sits at the bottom of the sheet.
struct KSPageSheet<Content: View, Bottom: View>: View {
    var top: CGFloat = 80
    var mascot: String? = nil
    /// Room kept free at the bottom for a keyboard drawn over the sheet (a top-level Keyboard).
    var bottomInset: CGFloat = 0
    /// false: only the scrim, so the screen under it shows (the family setup over the chat).
    var backdrop = true
    /// Content taller than the sheet: true keeps its top (a guide read from the start); false
    /// keeps its bottom (the chat, where the newest message is last).
    var alignTop = false
    @ViewBuilder let content: Content
    @ViewBuilder let bottom: Bottom

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 32, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 32, style: .continuous)
        let mint = Color(.sRGB, red: 0xb6 / 255, green: 0xf7 / 255, blue: 0xee / 255, opacity: 1)
        ZStack(alignment: .top) {
            if backdrop { Color.black }
            KinShield.color("sem.surface.scrim")
            if let mascot, !mascot.isEmpty {
                // Pyffe-illus "sheet": the picture is about 95 wide inside the 120 box.
                KSPicture(name: mascot, size: 120, inset: EdgeInsets(top: 22, leading: 15, bottom: 3, trailing: 10))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 40)
                    .padding(.top, max(0, top - 93))   // the 120 box sits 93 above the sheet in every frame
            }
            VStack(spacing: 0) {
                Capsule().fill(KinShield.color("sem.surface.alpha-bolder")).frame(width: 52, height: 4).padding(.vertical, 8)
                let column = VStack(alignment: .leading, spacing: 24) { content }
                    .padding(EdgeInsets(top: 20, leading: 20, bottom: 32, trailing: 20))
                    .frame(maxWidth: .infinity, alignment: .leading)
                ViewThatFits(in: .vertical) {
                    column.frame(maxHeight: .infinity, alignment: .top)
                    Color.clear.overlay(alignment: alignTop ? .top : .bottom) { column.fixedSize(horizontal: false, vertical: true) }.clipped()
                }
                // The field keeps its whole height; the conversation gives way.
                bottom
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
                Color.clear.frame(height: bottomInset)
            }
            .background(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    shape.fill(KinShield.color("sem.surface.base"))
                    Ellipse().fill(mint.opacity(0.2)).frame(width: 509, height: 367).blur(radius: 50).offset(x: -58, y: -234)
                }
                // The sheet's size, not the ellipse's (which pushed the right corner off screen).
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .topLeading)
                .clipShape(shape)
                .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: -4)
                .shadow(color: .black.opacity(0.05), radius: 1)
            }
            .padding(.top, top)
        }
        .frame(width: 393, height: 852)
    }
}

/// chatbot-header-mascot, M, horizontal: the 96 mascot with the title pill over its bottom 19.
/// The pill: sem.surface.info with a 1 sem.border.info edge, fully round, 8 / 20 inside, the
/// title in body-l medium sem.text.info.
struct KSMascotTitle: View {
    let title: String
    let mascot: String
    /// "XL" (onboarding's Hello!): a 200 mascot, the pill 42 up into it, 12 / 40 inside, the title
    /// in heading-xl medium.
    var size = "M"

    var body: some View {
        let xl = size == "XL"
        // The pill's top is 77 down the 96 mascot (Figma's gap says -24; the frames measure -19).
        VStack(spacing: xl ? -42 : -19) {
            KSPicture(name: mascot, size: xl ? 200 : 96, inset: xl ? EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8) : EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
            KSLine(text: title, style: xl ? "heading-xl" : "body-l", weight: .medium, color: "sem.text.info")
                .fixedSize()
                .padding(.vertical, xl ? 12 : 8)
                .padding(.horizontal, xl ? 40 : 20)
                .background(Capsule().fill(KinShield.color("sem.surface.info")))
                .overlay(Capsule().strokeBorder(KinShield.color("sem.border.info"), lineWidth: 1))
        }
        .frame(maxWidth: .infinity)
    }
}

/// bubble_chat. Role "app" (the assistant, at the start): white at 90% with a 1.5 edge (white
/// with black at 10% over it), radius 24 with its bottom-left corner 2, shadows 16 and 8, 16 /
/// 24 inside, the text in body-m secondary. With "mascot" or children it fills the row: the text
/// (primary, 218 wide, 20 under it) beside the 72 mascot, and the children (a ScanResult) 8 up
/// into that row. Role "user" (at the end): sem.surface.info, radius 24 with its bottom-right 4,
/// shadows 12 and 6, the text in body-m primary. Role "typing": black at 5%, 20 / 24 inside,
/// three 9 dots 12 apart (the first sem.surface.brand, the others sem.surface.alpha-bold).
/// Bubbles are at most 353 wide.
struct KSChatBubble<Content: View>: View {
    let role: String
    let text: String
    let mascot: String?
    let hasContent: Bool
    /// "primary": the app's text in the primary colour (onboarding); secondary otherwise.
    var textColor: String? = nil
    /// The app bubble fills the row (Figma's Full size=ON).
    var full = false
    /// A user message that could not be checked: the bubble turns sem.surface.critical with a 1
    /// sem.border.critical edge, and under it, at the end, 8 apart: a 12 icon (failIcon, in
    /// sem.icon.critical) and this note in caption-s tertiary, then "retry" in caption-s semibold.
    var failed: String? = nil
    var failIcon = "ic-solid-alert-circle"
    var retry: String? = nil
    @ViewBuilder let content: Content

    var body: some View {
        let style = KinShield.style("body-m")
        switch role {
        case "user":
            HStack {
                Spacer(minLength: 0)
                VStack(alignment: .leading, spacing: 8) {
                    richText(text, style: style, boldColor: nil)
                        .tokenParagraph(style, weight: .regular)
                        .foregroundStyle(KinShield.color("sem.text.primary"))
                    if hasContent { content }
                }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 24)
                    .background(UnevenRoundedRectangle(topLeadingRadius: 24, bottomLeadingRadius: 24, bottomTrailingRadius: 4, topTrailingRadius: 24, style: .continuous).fill(KinShield.color(failed == nil ? "sem.surface.info" : "sem.surface.critical")))
                    .overlay {
                        if failed != nil {
                            UnevenRoundedRectangle(topLeadingRadius: 24, bottomLeadingRadius: 24, bottomTrailingRadius: 4, topTrailingRadius: 24, style: .continuous)
                                .strokeBorder(KinShield.color("sem.border.critical"), lineWidth: 1)
                        }
                    }
                    .shadow(color: .black.opacity(0.05), radius: 6)
                    .shadow(color: .black.opacity(0.05), radius: 3)
            }
            .frame(maxWidth: .infinity)
            if let failed {
                HStack(spacing: 4) {
                    IconView(name: failIcon, size: 12).foregroundStyle(KinShield.color("sem.icon.critical"))
                    KSLine(text: failed, style: "caption-s", color: "sem.text.tertiary").fixedSize()
                    if let retry, !retry.isEmpty {
                        KSLine(text: retry, style: "caption-s", weight: .semibold).fixedSize().padding(.leading, 4)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, -16)
            }
        case "typing":
            HStack(spacing: 12) {
                Circle().fill(KinShield.color("sem.surface.brand")).frame(width: 9, height: 9)
                Circle().fill(KinShield.color("sem.surface.alpha-bold")).frame(width: 9, height: 9)
                Circle().fill(KinShield.color("sem.surface.alpha-bold")).frame(width: 9, height: 9)
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 24)
            .background(Self.appShape.fill(KinShield.color("color.black.a5")))
            .frame(maxWidth: .infinity, alignment: .leading)
        default:
            let withMascot = mascot != nil
            Group {
                if !withMascot && hasContent {
                    // Text, then what the bubble holds (a quote of a message, a list), 8 apart.
                    VStack(alignment: .leading, spacing: 8) {
                        if !text.isEmpty {
                            richText(text, style: style, boldColor: nil)
                                .tokenParagraph(style, weight: .regular)
                                .foregroundStyle(KinShield.color(textColor == "primary" ? "sem.text.primary" : "sem.text.secondary"))
                        }
                        content
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else if withMascot {
                    VStack(alignment: .leading, spacing: -8) {
                        HStack(alignment: .top, spacing: 8) {
                            richText(text, style: style, boldColor: nil)
                                .tokenParagraph(style, weight: .regular)
                                .foregroundStyle(KinShield.color("sem.text.primary"))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 4)
                                .padding(.bottom, 20)
                            if let mascot { KSPicture(name: mascot, size: 72, inset: EdgeInsets(top: 3, leading: 3, bottom: 3, trailing: 3)) }
                        }
                        content
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    richText(text, style: style, boldColor: nil)
                        .tokenParagraph(style, weight: .regular)
                        .foregroundStyle(KinShield.color(textColor == "primary" ? "sem.text.primary" : "sem.text.secondary"))
                        .frame(maxWidth: full ? .infinity : nil, alignment: .leading)
                }
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .background(Self.appShape.fill(KinShield.color("color.white.a90")))
            .overlay(Self.appShape.strokeBorder(Color.white, lineWidth: 1.5))
            .overlay(Self.appShape.strokeBorder(Color.black.opacity(0.1), lineWidth: 1.5))
            .modifier(KSShadow(kind: "raised"))
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    static var appShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: 24, bottomLeadingRadius: 2, bottomTrailingRadius: 24, topTrailingRadius: 24, style: .continuous)
    }
}

/// scan_result: a 0.5 sem.border.base edge, radius 12. The 60 header (12 / 16 inside, 8 apart):
/// a 32 status circle with a 2 white ring and a 16 white icon, the title in caption-l semibold;
/// colours per state in look(_:) (risk, medium, safe, unknown); state "loading" is
/// sem.surface.tertiary with no circle and the title in tertiary. The score in caption-s
/// secondary under the title; the action slot (Button White-Secondary XS) at the end. The body
/// (sem.surface.primary, 16 inside, 16 apart): "findings" as bullets (the list title in
/// caption-s secondary, 16 above lines of body-s, 28 apart) or "steps" with a spinner each
/// (body-s tertiary, 22 high, 8 apart); then the next-steps box (sem.surface.base, radius 8,
/// 20 / 16 inside, 12 apart): ic-solid-stars 16 and the title in caption-s secondary, then
/// "next" in body-s medium, or two loading bars (241 and 171 x 12, sem.surface.tertiary).
struct KSScanResult<Action: View>: View {
    let state: String
    let title: String
    let score: String
    let listTitle: String?
    let findings: [String]
    let steps: [String]
    let nextTitle: String
    let next: String?
    @ViewBuilder let action: Action

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        let look = Self.look(state)
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                if let circle = look.circle {
                    Circle()
                        .fill(KinShield.color(circle))
                        .overlay(Circle().strokeBorder(KinShield.color("sem.border.outer-primary"), lineWidth: 2))
                        .overlay(IconView(name: look.icon, size: 16).foregroundStyle(KinShield.color("sem.icon.primary-inv")))
                        .frame(width: 32, height: 32)
                }
                VStack(alignment: .leading, spacing: 0) {
                    KSLine(text: title, style: "caption-l", weight: .semibold, color: look.title)
                    KSLine(text: score, style: "caption-s", color: "sem.text.secondary")
                }
                Spacer(minLength: 0)
                action
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .frame(height: 60)
            .background(KinShield.color(look.header))
            VStack(alignment: .leading, spacing: 16) {
                if !findings.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        if let listTitle { KSLine(text: listTitle, style: "caption-s", color: "sem.text.secondary") }
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(Array(findings.enumerated()), id: \.offset) { _, line in
                                HStack(alignment: .top, spacing: 0) {
                                    KSLine(text: "•", style: "body-s").frame(width: 22)
                                    KSLine(text: line, style: "body-s", lines: nil)
                                }
                            }
                        }
                    }
                }
                if !steps.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(steps.enumerated()), id: \.offset) { _, line in
                            HStack(spacing: 8) {
                                KSSpinner()
                                KSLine(text: line, style: "body-s", color: "sem.text.tertiary")
                            }
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        IconView(name: "ic-solid-stars", size: 16).foregroundStyle(KinShield.color("sem.icon.secondary"))
                        KSLine(text: nextTitle, style: "caption-s", color: "sem.text.secondary")
                    }
                    if let next, !next.isEmpty {
                        KSLine(text: next, style: "body-s", weight: .medium, lines: nil)
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Capsule().fill(KinShield.color("sem.surface.tertiary")).frame(width: 241, height: 12)
                            Capsule().fill(KinShield.color("sem.surface.tertiary")).frame(width: 171, height: 12)
                        }
                    }
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(KinShield.color("sem.surface.base")))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(KinShield.color("sem.surface.primary"))
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(KinShield.color("sem.border.base"), lineWidth: 0.5))
    }

    /// Each verdict's header, status circle, icon and title colour (the scan_result variants,
    /// read 2026-12-14).
    static func look(_ state: String) -> (header: String, circle: String?, icon: String, title: String) {
        switch state {
        case "risk": return ("sem.surface.critical", "sem.surface.critical-alt", "ic-solid-alert-circle", "sem.text.critical")
        case "medium": return ("sem.surface.warning", "sem.surface.warning-alt", "ic-solid-alert-triangle", "sem.text.warning")
        case "safe": return ("sem.surface.active", "sem.surface.brand", "ic-solid-shield-check", "sem.text.brand-active")
        case "unknown": return ("sem.surface.tertiary", "sem.surface.neutral-alt", "ic-solid-help-circle", "sem.text.secondary")
        default: return ("sem.surface.tertiary", nil, "", "sem.text.tertiary")
        }
    }
}

/// scam_check_scale_result: the score on a 190 ring (19 thick, round ends) running clockwise
/// from 153 to 27 degrees, gap at the bottom, coloured by an angular gradient from the bottom
/// (sem.surface.brand at 20%, #18d6f2 at 30%, #eec33a at 38%, #f59e0b at 63%, #ef4444 from 70%),
/// with soft shadows 8 (down 6) and 2. A white 24 triangle (a 2 sem.border.bold edge) sits on the
/// ring at the score (0 at the start, 100 at the end), pointing outwards; no score, no triangle.
/// In the ring: the label in caption-m secondary with a 12 info icon, 65 down; under it the score
/// in heading-xl semibold and "/100" in hint-m secondary. Under the ring (it overlaps the ring's
/// bottom by 32): the title in 24 semibold, coloured by the verdict, and "model" in 10 tertiary,
/// 4 apart. 24 above, 16 below, 20 at the sides.
struct KSRiskGauge: View {
    let verdict: String
    let score: Double?
    let title: String
    let label: String
    let model: String?

    private static let start = 153.0
    private static let sweep = 234.0

    var body: some View {
        VStack(spacing: -32) {
            ZStack(alignment: .top) {
                Self.ring
                    .stroke(
                        AngularGradient(
                            stops: [
                                .init(color: KinShield.color("sem.surface.brand"), location: 0.2),
                                .init(color: Color(.sRGB, red: 24 / 255, green: 214 / 255, blue: 242 / 255), location: 0.3),
                                .init(color: Color(.sRGB, red: 238 / 255, green: 195 / 255, blue: 58 / 255), location: 0.38),
                                .init(color: Color(.sRGB, red: 245 / 255, green: 158 / 255, blue: 11 / 255), location: 0.63),
                                .init(color: Color(.sRGB, red: 239 / 255, green: 68 / 255, blue: 68 / 255), location: 0.7),
                                .init(color: Color(.sRGB, red: 239 / 255, green: 68 / 255, blue: 68 / 255), location: 0.8),
                            ],
                            center: .center,
                            startAngle: .degrees(90),
                            endAngle: .degrees(450)
                        ),
                        style: StrokeStyle(lineWidth: 19, lineCap: .round)
                    )
                    .frame(width: 190, height: 190)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 6)
                    .shadow(color: .black.opacity(0.05), radius: 1)
                if let score {
                    let angle = (Self.start + Self.sweep * min(max(score, 0), 100) / 100) * .pi / 180
                    KSPointer()
                        .fill(Color.white)
                        .overlay(KSPointer().stroke(KinShield.color("sem.border.bold"), lineWidth: 2))
                        .frame(width: 24, height: 24)
                        .rotationEffect(.radians(angle))
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 3)
                        .offset(x: 85.5 * cos(angle), y: 95 - 12 + 85.5 * sin(angle))
                }
                VStack(spacing: 0) {
                    HStack(spacing: 4) {
                        KSLine(text: label, style: "caption-m", color: "sem.text.secondary").fixedSize()
                        IconView(name: "ic-line-info-circle", size: 12).foregroundStyle(KinShield.color("sem.icon.secondary"))
                    }
                    HStack(alignment: .lastTextBaseline, spacing: 2) {
                        KSLine(text: score.map { String(Int($0.rounded())) } ?? "--", style: "heading-xl", weight: .semibold).fixedSize()
                        if score != nil { KSLine(text: "/100", style: "hint-m", color: "sem.text.secondary").fixedSize() }
                    }
                }
                .padding(.top, 65)
            }
            .frame(width: 190, height: 190)
            VStack(spacing: 4) {
                Text(title)
                    .font(.token(KinShield.style("heading-m").family, size: 24).weight(.semibold))
                    .foregroundStyle(KinShield.color(Self.titleColor(verdict)))
                    .frame(height: 32)
                if let model, !model.isEmpty { KSLine(text: model, style: "hint-m", color: "sem.text.tertiary") }
            }
        }
        .padding(EdgeInsets(top: 24, leading: 20, bottom: 16, trailing: 20))
        .frame(maxWidth: .infinity)
    }

    static func titleColor(_ verdict: String) -> String {
        switch verdict {
        case "risk": return "sem.text.critical"
        case "medium": return "sem.text.warning"
        case "safe": return "sem.text.brand-active"
        default: return "sem.text.secondary"
        }
    }

    /// The arc's centre line: radius 85.5 in the 190 box.
    static var ring: Path {
        Path { path in
            path.addArc(center: CGPoint(x: 95, y: 95), radius: 85.5, startAngle: .degrees(start), endAngle: .degrees(start + sweep), clockwise: false)
        }
    }
}

/// The score pointer: a triangle with soft corners pointing along +x (rotated to the score).
private struct KSPointer: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX + 3, y: rect.minY + 2))
        path.addLine(to: CGPoint(x: rect.minX + 3, y: rect.maxY - 2))
        path.closeSubpath()
        return path
    }
}

/// status-bg: the glow at the top of a result screen, 393 wide and 300 high, drawn from the very
/// top. An ellipse 509 x 367 at (-58, -150), blurred 48, fading from 90% to 50% of the verdict's
/// tint (risk sem.surface.critical, medium #fef5db, safe #b8f7fe, unknown sem.surface.tertiary),
/// and a 252 white icon at 40% at (220, 24) (alert-circle, alert-triangle, shield-check,
/// shield-slash).
struct KSStatusGlow: View {
    let verdict: String

    var body: some View {
        let tint: Color = {
            switch verdict {
            case "risk": return KinShield.color("sem.surface.critical")
            case "medium": return Color(.sRGB, red: 254 / 255, green: 245 / 255, blue: 219 / 255, opacity: 1)
            case "safe": return Color(.sRGB, red: 184 / 255, green: 247 / 255, blue: 254 / 255, opacity: 1)
            default: return KinShield.color("sem.surface.tertiary")
            }
        }()
        let icon: String = {
            switch verdict {
            case "risk": return "ic-solid-alert-circle"
            case "medium": return "ic-solid-alert-triangle"
            case "safe": return "ic-solid-shield-check"
            default: return "ic-solid-shield-slash"
            }
        }()
        ZStack(alignment: .topLeading) {
            Ellipse()
                .fill(LinearGradient(colors: [tint.opacity(0.9), tint.opacity(0.5)], startPoint: .top, endPoint: .bottom))
                .frame(width: 509, height: 367)
                .blur(radius: 24)
                .offset(x: -58, y: -150)
            IconView(name: icon, size: 252)
                .foregroundStyle(KinShield.color("sem.icon.primary-ist"))
                .opacity(0.4)
                .offset(x: 220, y: 24)
        }
        .frame(width: 393, height: 300, alignment: .topLeading)
    }
}

/// ds-spinner, Indeterminate, Neutral, 16: an open ring (Figma: 2.5, drawn 2 here to look as
/// thin as Figma's picture) fading round from clear to comp.progressing.fill-start.
struct KSSpinner: View {
    var body: some View {
        Circle()
            .inset(by: 1.25)
            .trim(from: 0.15, to: 1)
            .stroke(AngularGradient(colors: [KinShield.color("comp.progressing.fill-start").opacity(0), KinShield.color("comp.progressing.fill-start")], center: .center, startAngle: .degrees(54), endAngle: .degrees(360)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .rotationEffect(.degrees(-90))
            .frame(width: 16, height: 16)
    }
}

/// ds-chip, Size M, as KinShield's device filter: 40 high, at least 60 wide ("All"), fully
/// round, 8 / 12 inside, 8 apart.
/// Selected (Selected-Strong): sem.surface.brand with the label in sem.text.primary-ist. Not
/// selected (Valid): sem.surface.primary with the label in primary. The label in caption-l
/// medium, after a 24 device avatar when "initials" is set. (The Headless Chip component draws
/// KinSense's chip; this one is measured on Alert OWNER 4147:56305.)
struct KSFilterChip: View {
    let label: String
    let initials: String?
    let selected: Bool

    var body: some View {
        HStack(spacing: 8) {
            if let initials, !initials.isEmpty {
                KSDeviceAvatar(initials: initials, size: 24, state: "safe", badge: nil)
            }
            KSLine(text: label, style: "caption-l", weight: .medium, color: selected ? "sem.text.primary-ist" : "sem.text.primary").fixedSize()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .frame(minWidth: 60)
        .frame(height: 40)
        .background(Capsule().fill(KinShield.color(selected ? "sem.surface.brand" : "sem.surface.primary")))
    }
}

/// The price on a plan card (paywall): the price in subheading-m medium; under it, 4 apart, the
/// price a month and the old price struck through, both caption-m tertiary, 4 apart. "save": a
/// chip at the top right (sem.surface.brand, radius 6, 4 / 8 inside, hint-l semibold
/// sem.text.primary-ist).
struct KSPlanPrice: View {
    let price: String
    let perMonth: String?
    let was: String?
    let save: String?

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                KSLine(text: price, style: "subheading-m", weight: .medium)
                if perMonth != nil || was != nil {
                    HStack(spacing: 4) {
                        if let perMonth { KSLine(text: perMonth, style: "caption-m", color: "sem.text.tertiary").fixedSize() }
                        if let was { KSLine(text: was, style: "caption-m", color: "sem.text.tertiary").strikethrough().fixedSize() }
                    }
                }
            }
            Spacer(minLength: 0)
            if let save, !save.isEmpty {
                KSLine(text: save, style: "hint-l", weight: .semibold, color: "sem.text.primary-ist")
                    .fixedSize()
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(KinShield.color("sem.surface.brand")))
            }
        }
    }
}

/// sub_banner_card (settings): sem.surface.primary with a 0.5 sem.border.active edge, radius 16,
/// 16 / 20 inside, 8 apart; a teal glow (#14b8a6 at 10%, 425 x 307 at (80, -121), blurred 204)
/// cut to the card. The eyebrow (a 16 icon, secondary, and the text in caption-s secondary, 4
/// apart), then the title in body-m semibold, 4 under it; the action slot (Button Primary XS).
struct KSPromoCard<Action: View>: View {
    let eyebrow: String?
    let icon: String
    let title: String
    @ViewBuilder let action: Action

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        let teal = Color(.sRGB, red: 0x14 / 255, green: 0xb8 / 255, blue: 0xa6 / 255, opacity: 1)
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                if let eyebrow, !eyebrow.isEmpty {
                    HStack(spacing: 4) {
                        IconView(name: icon, size: 16).foregroundStyle(KinShield.color("sem.icon.secondary"))
                        KSLine(text: eyebrow, style: "caption-s", color: "sem.text.secondary")
                    }
                }
                KSLine(text: title, style: "body-m", weight: .semibold)
            }
            action
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                shape.fill(KinShield.color("sem.surface.primary"))
                Ellipse().fill(teal.opacity(0.1)).frame(width: 425, height: 307).blur(radius: 60).offset(x: 80, y: -121)
            }
            .clipShape(shape)
        }
        .overlay(shape.strokeBorder(KinShield.color("sem.border.active"), lineWidth: 0.5))
    }
}

/// content_inside_bubble: a white box (sem.surface.primary, a 0.5 sem.border.base edge, radius
/// 8, 20 inside, 8 apart) quoting a message in a bubble: the sender in caption-l bold, the text
/// in body-s (**…** semibold).
struct KSQuoteBox: View {
    let title: String?
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title, !title.isEmpty { KSLine(text: title, style: "caption-l", weight: .bold) }
            richText(text, style: KinShield.style("body-s"), boldColor: nil)
                .tokenParagraph(KinShield.style("body-s"), weight: .regular)
                .foregroundStyle(KinShield.color("sem.text.primary"))
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(KinShield.color("sem.surface.primary")))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(KinShield.color("sem.border.base"), lineWidth: 0.5))
    }
}

/// A bulleted list in a bubble: one item per line, body-m primary, the bullet in a 16 column,
/// **…** semibold.
struct KSBulletList: View {
    let items: [String]
    /// "marker": "check" (the chat's "KinShield is ready to protect you"): a 24 ic-solid-check-circle
    /// in sem.icon.info, 8 before each item, items 8 apart.
    var checks = false

    var body: some View {
        let style = KinShield.style("body-m")
        VStack(alignment: .leading, spacing: checks ? 8 : 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .top, spacing: checks ? 8 : 0) {
                    if checks {
                        IconView(name: "ic-solid-check-circle", size: 24).foregroundStyle(KinShield.color("sem.icon.info"))
                    } else {
                        KSLine(text: "•", style: "body-m").frame(width: 16)
                    }
                    richText(item, style: style, boldColor: nil)
                        .tokenParagraph(style, weight: .regular)
                        .foregroundStyle(KinShield.color("sem.text.primary"))
                }
            }
        }
    }
}

/// ds-input-inline as KinShield draws it (Size L): the label in caption-m medium tertiary with a
/// critical "*" when required, 6 above the field; the field 48 high, comp.input.fill, radius 8,
/// 16 at the sides, 12 apart: an optional 24 lead icon (a flag), the value in body-s primary or
/// the placeholder in sem.text.quaternary, the caret when focused, a 16 chevron for a "select".
/// Focused: a 1 sem.border.active edge. The hint under it in caption-s tertiary, 6 apart.
/// "prefix" (a country code, +84) goes first in body-s medium with a 1 x 20 sem.border.base line
/// after it; "error" turns the edge (1) and the hint sem.*.critical (Invalid phone number).
struct KSTextField: View {
    let label: String?
    let required: Bool
    let placeholder: String
    let value: String?
    let focus: Bool
    let leadIcon: String?
    let select: Bool
    let hint: String?
    var prefix: String? = nil
    var error = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        VStack(alignment: .leading, spacing: 6) {
            if let label, !label.isEmpty {
                HStack(spacing: 0) {
                    KSLine(text: label, style: "caption-m", weight: .medium, color: "sem.text.tertiary").fixedSize()
                    if required { KSLine(text: "*", style: "caption-m", weight: .medium, color: "sem.text.critical").fixedSize() }
                }
            }
            HStack(spacing: 12) {
                if let leadIcon, !leadIcon.isEmpty { IconView(name: leadIcon, size: 24) }
                if let prefix, !prefix.isEmpty {
                    KSLine(text: prefix, style: "body-s", weight: .medium).fixedSize()
                    Rectangle().fill(KinShield.color("sem.border.base")).frame(width: 1, height: 20)
                }
                HStack(spacing: 0) {
                    if focus { Rectangle().fill(KinShield.color("sem.border.brand")).frame(width: 2, height: 22) }
                    if let value, !value.isEmpty {
                        KSLine(text: value, style: "body-s")
                    } else {
                        KSLine(text: placeholder, style: "body-s", color: "sem.text.quaternary")
                    }
                    Spacer(minLength: 0)
                }
                if select { IconView(name: "ic-line-chevron-down", size: 16).foregroundStyle(KinShield.color("sem.icon.secondary")) }
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(shape.fill(KinShield.color("comp.input.fill")))
            .overlay(shape.strokeBorder(error ? KinShield.color("sem.border.critical") : (focus ? KinShield.color("sem.border.active") : .clear), lineWidth: 1))
            if let hint, !hint.isEmpty {
                Text(hint)
                    .tokenParagraph(KinShield.style("caption-s"), weight: .regular)
                    .foregroundStyle(KinShield.color(error ? "sem.text.critical" : "sem.text.tertiary"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The rings behind onboarding's Hello!: three circles centred 197 across and 478 down the
/// screen, each a radial fade from clear: 650 (to white), 361 (to white at 70%), 505 (#eae9e1
/// to white at 60%), drawn in that order. Place it in a top-level Free node at x 0, y 0.
struct KSRings: View {
    var body: some View {
        let sand = Color(.sRGB, red: 0xea / 255, green: 0xe9 / 255, blue: 0xe1 / 255, opacity: 1)
        ZStack {
            Circle().fill(RadialGradient(colors: [Color.white.opacity(0), Color.white], center: .center, startRadius: 0, endRadius: 325)).frame(width: 650, height: 650)
            Circle().fill(RadialGradient(colors: [Color.white.opacity(0), Color.white.opacity(0.7)], center: .center, startRadius: 0, endRadius: 180)).frame(width: 361, height: 361)
            Circle().fill(RadialGradient(colors: [sand.opacity(0), Color.white.opacity(0.6)], center: .center, startRadius: 0, endRadius: 252)).frame(width: 505, height: 505)
        }
        .frame(width: 393, height: 852)
        .position(x: 197, y: 478)
        .frame(width: 393, height: 852)
        .allowsHitTesting(false)
    }
}

/// A chat that has run past the screen (onboarding): children stacked 24 apart with 20 at the
/// sides and above, in a box "height" high; when they are taller, the newest (the bottom) shows,
/// as a chat scrolled to its end. Place it in a Free node at y 116 (under the top bar).
struct KSChatColumn<Content: View>: View {
    let height: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        let column = VStack(alignment: .leading, spacing: 24) { content }
            .padding(EdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20))
            .frame(width: 393, alignment: .leading)
        ViewThatFits(in: .vertical) {
            column.frame(maxHeight: .infinity, alignment: .top)
            Color.clear.overlay(alignment: .bottom) { column.fixedSize(horizontal: false, vertical: true) }.clipped()
        }
        .frame(width: 393, height: height)
    }
}

/// Pyffe-process: the steps of a setup sheet. 24 circles 16 apart joined by a line: done ones
/// sem.surface.info-alt with a white 14 check; the current one white with a 1 sem.border.info edge
/// and its number in caption-s semibold sem.text.info; later ones with a 1 sem.border.base edge and
/// the number in tertiary. Drawn from the frames (the parts were not read one by one).
struct KSStepDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(1...max(count, 1), id: \.self) { step in
                if step > 1 {
                    Rectangle().fill(KinShield.color(step <= current ? "sem.border.info" : "sem.border.base")).frame(width: 16, height: 1)
                }
                Group {
                    if step < current {
                        Circle().fill(KinShield.color("sem.surface.info-alt"))
                            .overlay(IconView(name: "ic-line-check", size: 14).foregroundStyle(Color.white))
                    } else {
                        Circle().fill(Color.white)
                            .overlay(Circle().strokeBorder(KinShield.color(step == current ? "sem.border.info" : "sem.border.base"), lineWidth: 1))
                            .overlay(KSLine(text: String(step), style: "caption-s", weight: .semibold, color: step == current ? "sem.text.info" : "sem.text.tertiary"))
                    }
                }
                .frame(width: 24, height: 24)
            }
        }
    }
}

/// A protection to choose (KS_single_card with a list item): white at 80%, radius 20, 24 inside; an
/// 80 picture, 8 to the title (body-m medium) and the subtitle (caption-m tertiary, 2 apart), and a
/// 24 checkbox at the end (ds-checkbox M: chosen sem.icon.info, radius 6, a white check; not chosen
/// white with a 1.5 sem.border.bolder edge). Chosen cards have a 1.5 sem.border.info edge.
struct KSSelectCard: View {
    let picture: String
    let title: String
    let subtitle: String
    let selected: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        HStack(spacing: 16) {
            HStack(spacing: 8) {
                KSPicture(name: picture, size: 80)
                VStack(alignment: .leading, spacing: 2) {
                    KSLine(text: title, style: "body-m", weight: .medium)
                    KSLine(text: subtitle, style: "caption-m", color: "sem.text.tertiary", lines: nil)
                }
            }
            Spacer(minLength: 0)
            Group {
                if selected {
                    RoundedRectangle(cornerRadius: 6, style: .continuous).fill(KinShield.color("sem.icon.info"))
                        .overlay(IconView(name: "ic-line-check", size: 16).foregroundStyle(Color.white))
                } else {
                    RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.white)
                        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(KinShield.color("sem.border.bolder"), lineWidth: 1.5))
                }
            }
            .frame(width: 24, height: 24)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(Color.white.opacity(0.8)))
        .overlay(shape.strokeBorder(KinShield.color(selected ? "sem.border.info" : "sem.border.base"), lineWidth: selected ? 1.5 : 1))
        .modifier(KSShadow(kind: "raised"))
    }
}

/// permissin_list: a permission a protection needs. The title in body-m with, at its end,
/// "Enabled" (caption-s sem.text.info) or an Enable button (Primary XS); the subtitle in caption-m
/// tertiary, 2 under it. Put it in a SingleCard.
struct KSPermissionRow: View {
    let title: String
    let subtitle: String
    let enabled: Bool
    let event: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .top, spacing: 4) {
                KSLine(text: title, style: "body-m", lines: nil)
                Spacer(minLength: 0)
                if enabled {
                    KSLine(text: "Enabled", style: "caption-s", color: "sem.text.info").fixedSize().padding(.top, 4)
                } else {
                    KSLine(text: "Enable", style: "action.xs", weight: .semibold, color: "comp.button.content")
                        .fixedSize()
                        .padding(.horizontal, 12)
                        .frame(height: 24)
                        .background(Capsule().fill(KinShield.color("comp.button.primary.fill")))
                        .modifier(TapEmit(event: event))
                }
            }
            KSLine(text: subtitle, style: "caption-m", color: "sem.text.tertiary", lines: nil)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A device in the family list (KS_single_card with ds-list-item): a 48 device avatar (its state
/// gives the tone), an optional tag above the name ("This device": ds-badge Label, Brand,
/// sem.surface.active, radius 4, the text in caption-s semibold sem.accent.brand.base), the name in
/// body-m medium, the status in caption-m tertiary; a 32 round Secondary button with a 16 trash
/// at the end. Put it in a SingleCard (20 above, 24 around).
struct KSDeviceRow: View {
    let initials: String
    let name: String
    let status: String
    let state: String
    let tag: String?
    let event: String?

    var body: some View {
        HStack(spacing: 16) {
            KSDeviceAvatar(initials: initials, size: 48, state: state, badge: nil)
            VStack(alignment: .leading, spacing: 2) {
                if let tag, !tag.isEmpty {
                    KSLine(text: tag, style: "caption-s", weight: .semibold, color: "sem.accent.brand.base")
                        .fixedSize()
                        .padding(.horizontal, 8)
                        .frame(height: 20)
                        .background(RoundedRectangle(cornerRadius: 4, style: .continuous).fill(KinShield.color("sem.surface.active")))
                }
                KSLine(text: name, style: "body-m", weight: .medium).padding(.vertical, 2)
                KSLine(text: status, style: "caption-m", color: "sem.text.tertiary")
            }
            Spacer(minLength: 0)
            IconView(name: "ic-solid-trash", size: 16)
                .foregroundStyle(KinShield.color("sem.icon.primary"))
                .frame(width: 32, height: 32)
                .background(Circle().fill(KinShield.color("comp.button.secondary.fill")))
                .modifier(TapEmit(event: event))
        }
    }
}

/// vetor_details.card: a small count under the chart: sem.surface.primary, a 0.5 sem.border.base
/// edge, radius 16, 16 inside; a 24 circle in color.yellow.500 (calls) or color.indigo.500 (web)
/// with a 12 white icon, 16 before the value (body-m) and its label (hint-m tertiary).
struct KSMiniStat: View {
    let icon: String
    let tone: String
    let value: String
    let label: String

    var body: some View {
        HStack(spacing: 16) {
            Circle().fill(KinShield.color(tone == "indigo" ? "color.indigo.500" : "color.yellow.500"))
                .overlay(IconView(name: icon, size: 12).foregroundStyle(Color.white))
                .frame(width: 24, height: 24)
            // The texts take the rest of the row (a Spacer beside them took half and cut the label).
            VStack(alignment: .leading, spacing: 0) {
                KSLine(text: value, style: "body-m")
                KSLine(text: label, style: "hint-m", color: "sem.text.tertiary")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(KinShield.color("sem.surface.primary")))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(KinShield.color("sem.border.base"), lineWidth: 0.5))
    }
}

/// Pyffe - snackbar, Success: at the top of the screen (64 down, 20 at the sides) a 48 pill,
/// sem.surface.success with a 0.5 sem.border.success edge; the text in caption-l primary 84 in;
/// the 72 mascot hangs off its left end at (16, 37) of the screen. Place it in a top-level Free
/// node at x 0, y 0.
struct KSToast: View {
    let text: String
    let mascot: String
    /// "success" (green), "critical" (red: "Failed to restore") or "neutral" (white: "Connecting your DNS...").
    var tone = "success"

    var body: some View {
        ZStack(alignment: .topLeading) {
            HStack {
                // Two lines when it needs them ("A new code has been sent, please check your email.").
                KSLine(text: text, style: "caption-l", lines: nil)
                    .padding(.leading, 64)
                    .padding(.trailing, 16)
                    .padding(.vertical, 8)
                Spacer(minLength: 0)
            }
            .frame(minHeight: 48)
            .background(Capsule().fill(KinShield.color(tone == "neutral" ? "sem.surface.primary" : "sem.surface.\(tone)")))
            .overlay(Capsule().strokeBorder(KinShield.color(tone == "neutral" ? "sem.border.base" : "sem.border.\(tone)"), lineWidth: 0.5))
            .padding(EdgeInsets(top: 64, leading: 20, bottom: 0, trailing: 20))
            KSPicture(name: mascot, size: 72).offset(x: 16, y: 37)
        }
        .frame(width: 393, alignment: .topLeading)
    }
}

/// Pyffe-modal: the scrim (sem.surface.scrim) over the screen and, 16 from the sides and 24 from
/// the bottom, a white card (sem.surface.cont, radius 32): the title in subheading-m semibold and
/// the text in body-m tertiary, 8 apart, 24 inside; an optional 160 picture centred, 24 under;
/// the buttons slot stacked 12 apart with 24 around. Place it in a top-level Free node with
/// "over": true at x 0, y 0.
struct KSDialog<Buttons: View>: View {
    let title: String
    let text: String
    let picture: String?
    /// Centred title and text (the "proceed anyway?" warning on an unsafe site).
    var center = false
    /// A 48 sem.surface.critical tile (radius 12, a 0.5 sem.border.critical edge) with this 24 icon in sem.icon.critical, centred above the
    /// title, 16 apart (leaving the family, removing a device).
    var icon: String? = nil
    /// Lines under the text, each after a 16 check, caption-l secondary, 8 apart.
    var bullets: [String] = []
    @ViewBuilder let buttons: Buttons

    var body: some View {
        ZStack(alignment: .bottom) {
            KinShield.color("sem.surface.scrim")
            VStack(spacing: 0) {
                VStack(alignment: center ? .center : .leading, spacing: 8) {
                    if let icon, !icon.isEmpty {
                        RoundedRectangle(cornerRadius: 12, style: .continuous).fill(KinShield.color("sem.surface.critical"))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(KinShield.color("sem.border.critical"), lineWidth: 0.5))
                            .overlay(IconView(name: icon, size: 24).foregroundStyle(KinShield.color("sem.icon.critical")))
                            .frame(width: 48, height: 48)
                            .padding(.bottom, 8)
                    }
                    Text(title).tokenParagraph(KinShield.style("subheading-m"), weight: .semibold).foregroundStyle(KinShield.color("sem.text.primary")).multilineTextAlignment(center ? .center : .leading)
                    Text(text).tokenParagraph(KinShield.style("body-m"), weight: .regular).foregroundStyle(KinShield.color("sem.text.tertiary")).multilineTextAlignment(center ? .center : .leading)
                    if !bullets.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(Array(bullets.enumerated()), id: \.offset) { _, line in
                                HStack(alignment: .firstTextBaseline, spacing: 8) {
                                    IconView(name: "ic-line-check", size: 16).foregroundStyle(KinShield.color("sem.icon.secondary"))
                                    KSLine(text: line, style: "caption-l", color: "sem.text.secondary", lines: nil)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                }
                .frame(maxWidth: .infinity, alignment: center ? .center : .leading)
                .padding(EdgeInsets(top: 24, leading: 24, bottom: 0, trailing: 24))
                if let picture, !picture.isEmpty {
                    KSPicture(name: picture, size: 160).padding(.top, 24)
                }
                VStack(spacing: 12) { buttons }.padding(24)
            }
            .background(RoundedRectangle(cornerRadius: 32, style: .continuous).fill(KinShield.color("sem.surface.cont")))
            .padding(EdgeInsets(top: 0, leading: 16, bottom: 24, trailing: 16))
        }
        .frame(width: 393, height: 852)
    }
}

/// A choice in a "View by" sheet (KS_single_card with ds-list-item and ds-radio M): white at
/// 80%, radius 20, 24 inside; an optional 48 device avatar, 16 to the title (body-m) and a note
/// under it (an info icon 12 and caption-s tertiary); a 24 radio at the end (chosen: a 1.5
/// sem.border.info ring with an 12 sem.icon.info dot; not chosen: a 1.5 sem.border.bolder ring;
/// disabled: at 40%). The chosen card has a 1.5 sem.border.info edge.
struct KSChoiceCard: View {
    let title: String
    let note: String?
    let initials: String?
    let selected: Bool
    let disabled: Bool
    /// A 24 lead icon (a language's flag), 12 before the title.
    var icon: String? = nil
    /// A line under the title in caption-l secondary (scam detection models).
    var subtitle: String? = nil
    /// false: the row alone, to stack inside one SingleCard (scam detection), aligned to the top.
    var card = true

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        HStack(alignment: card ? .center : .top, spacing: 16) {
            if let initials, !initials.isEmpty { KSDeviceAvatar(initials: initials, size: 48, state: "safe", badge: nil) }
            if let icon, !icon.isEmpty { IconView(name: icon, size: 24).padding(.trailing, -4) }
            VStack(alignment: .leading, spacing: 2) {
                KSLine(text: title, style: "body-m")
                if let subtitle, !subtitle.isEmpty { KSLine(text: subtitle, style: "caption-l", color: "sem.text.secondary", lines: nil) }
                if let note, !note.isEmpty {
                    HStack(spacing: 4) {
                        IconView(name: "ic-line-info-circle", size: 12).foregroundStyle(KinShield.color("sem.icon.secondary"))
                        KSLine(text: note, style: "caption-s", color: "sem.text.tertiary")
                    }
                }
            }
            Spacer(minLength: 0)
            ZStack {
                Circle().strokeBorder(KinShield.color(selected ? "sem.border.info" : "sem.border.bolder"), lineWidth: 1.5)
                if selected { Circle().fill(KinShield.color("sem.icon.info")).frame(width: 12, height: 12) }
            }
            .frame(width: 24, height: 24)
            .opacity(disabled ? 0.4 : 1)
        }
        .padding(card ? 24 : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { if card { shape.fill(Color.white.opacity(0.8)) } }
        .overlay { if card { shape.strokeBorder(KinShield.color(selected ? "sem.border.info" : "sem.border.base"), lineWidth: selected ? 1.5 : 1) } }
    }
}

/// ds-rating-star: five 40 stars 22 apart (288 wide); the first "value" in color.amber.400, the
/// rest in sem.surface.tertiary.
struct KSStars: View {
    let value: Int

    var body: some View {
        HStack(spacing: 22) {
            ForEach(1...5, id: \.self) { star in
                IconView(name: "ic-solid-star", size: 40)
                    .foregroundStyle(KinShield.color(star <= value ? "color.amber.400" : "sem.surface.tertiary"))
            }
        }
    }
}

/// ds-chip, Size S, square (app feedback topics): 32 high, radius 6, 6 / 16 inside, the label in
/// caption-m medium primary; white with a 0.5 black edge, or chosen: sem.surface.active with a
/// sem.border.brand edge. Size XS (the recent numbers to block): 28 high, 8 at the sides, the
/// label in caption-s medium, a 1 sem.border.base edge.
struct KSTagChip: View {
    let label: String
    let selected: Bool
    var small = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        KSLine(text: label, style: small ? "caption-s" : "caption-m", weight: .medium)
            .fixedSize()
            .padding(.horizontal, small ? 8 : 16)
            .frame(height: small ? 28 : 32)
            .background(shape.fill(selected ? KinShield.color("sem.surface.active") : Color.white))
            .overlay(shape.strokeBorder(selected ? KinShield.color("sem.border.brand") : (small ? KinShield.color("sem.border.base") : Color.black), lineWidth: small ? 1 : 0.5))
    }
}

/// call identify: the card KinShield lays over an incoming call. 353 x 208, radius 24, an
/// orange fade (color.orange.500 to color.orange.400); the eyebrow in caption-l medium white, the
/// verdict in heading-l semibold white under it, centred; at the bottom a white pill (40 high)
/// with the mascot (48) hanging off its left end and the advice in caption-m medium primary.
/// A close cross (20, white at 80%) in the top right corner.
/// Drawn from the frame; the card's parts were not read one by one.
struct KSCallAlert: View {
    let eyebrow: String
    let title: String
    let note: String
    let mascot: String

    var body: some View {
        VStack(spacing: 4) {
            KSLine(text: eyebrow, style: "caption-l", weight: .medium, color: "sem.text.primary-ist")
            KSLine(text: title, style: "heading-l", weight: .semibold, color: "sem.text.primary-ist")
            Spacer(minLength: 0)
            HStack(spacing: 4) {
                KSPicture(name: mascot, size: 48).offset(x: -6)
                KSLine(text: note, style: "caption-m", weight: .medium)
                Spacer(minLength: 0)
            }
            .frame(height: 40)
            .background(Capsule().fill(Color.white).padding(.leading, 12))
        }
        .padding(EdgeInsets(top: 28, leading: 16, bottom: 32, trailing: 16))
        .frame(width: 353, height: 208)
        .overlay(alignment: .topTrailing) {
            IconView(name: "ic-line-x-mark", size: 20)
                .foregroundStyle(KinShield.color("sem.icon.primary-ist").opacity(0.8))
                .padding(16)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(colors: [KinShield.color("color.orange.500"), KinShield.color("color.orange.400")], startPoint: .top, endPoint: .bottom))
        )
    }
}

/// The update progress ring (update model, Downloading / Verifying): 160 across in a 180 box; a
/// white track (sem.surface.primary) 16 wide, and over it, from the top clockwise, the done part
/// in sem.surface.brand, 11.7 wide and 2 in (Figma: arcs with inner radius 0.8 and 0.85). The
/// percentage in body-l medium sem.text.secondary in the middle.
struct KSProgressRing: View {
    let value: Double

    var body: some View {
        let done = min(max(value, 0), 100) / 100
        ZStack {
            Circle().strokeBorder(KinShield.color("sem.surface.primary"), lineWidth: 16).frame(width: 160, height: 160)
            Circle()
                .trim(from: 0, to: done)
                .stroke(KinShield.color("sem.surface.brand"), lineWidth: 11.7)
                .rotationEffect(.degrees(-90))
                .frame(width: 156 - 11.7, height: 156 - 11.7)
            KSLine(text: "\(Int(value.rounded()))%", style: "body-l", weight: .medium, color: "sem.text.secondary")
        }
        .frame(width: 180, height: 180)
    }
}

/// A step of the permission guides ("How to enable ... permission"): a 24 circle
/// (sem.surface.alpha) with the number in caption-s semibold secondary, and 16 after it the text
/// in caption-l primary. In the text, [[words]] are the thing to tap (medium, sem.text.link-active)
/// and <app/name> puts that app's 18 icon (images/app/name) in the line. An optional note under it
/// in caption-s tertiary, 4 apart; the children (the screenshot card) 16 under.
struct KSStep<Content: View>: View {
    let number: String
    let text: String
    let note: String?
    @ViewBuilder let content: Content
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            KSLine(text: number, style: "caption-s", weight: .semibold, color: "sem.text.secondary")
                .frame(width: 24, height: 24)
                .background(Circle().fill(KinShield.color("sem.surface.alpha")))
            VStack(alignment: .leading, spacing: 0) {
                line
                    .tokenParagraph(KinShield.style("caption-l"), weight: .regular)
                    .foregroundStyle(KinShield.color("sem.text.primary"))
                    .padding(.top, 2)
                if let note, !note.isEmpty {
                    KSLine(text: note, style: "caption-s", color: "sem.text.tertiary", lines: nil).padding(.top, 4)
                }
                content.padding(.top, 16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// The text with its tap targets and app icons, as one wrapping Text.
    private var line: Text {
        var result = Text("")
        var rest = Substring(text)
        while !rest.isEmpty {
            if rest.hasPrefix("[["), let end = rest.range(of: "]]") {
                let words = rest[rest.index(rest.startIndex, offsetBy: 2)..<end.lowerBound]
                result = result + Text(String(words)).fontWeight(.medium).foregroundColor(KinShield.color("sem.text.link-active"))
                rest = rest[end.upperBound...]
            } else if rest.hasPrefix("<"), let end = rest.firstIndex(of: ">") {
                let name = String(rest[rest.index(after: rest.startIndex)..<end])
                if let image = loadProductImage(name, in: productFolder) {
                    let icon = UIGraphicsImageRenderer(size: CGSize(width: 18, height: 18)).image { _ in image.draw(in: CGRect(x: 0, y: 0, width: 18, height: 18)) }
                    result = result + Text(Image(uiImage: icon)).baselineOffset(-3)
                }
                rest = rest[rest.index(after: end)...]
            } else {
                let next = rest.dropFirst().firstIndex { $0 == "[" || $0 == "<" } ?? rest.endIndex
                result = result + Text(String(rest[rest.startIndex..<next]))
                rest = rest[next...]
            }
        }
        return result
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
    /// "S" (the paywall's Monthly / Annual): items 30 high, radius 12 around and 8 on the
    /// selected item, labels body-s semibold in primary or secondary.
    var size = "M"
    /// "Underline" (ds-tabs Type=Tabs, family management): items share the width, 42 high with
    /// 8 above; labels body-s semibold, primary when selected and tertiary otherwise; a 2
    /// sem.surface.brand bar under the selected one; a 1 sem.border.subtle line under all.
    var type = "Pills"

    var body: some View {
        if type == "Underline" { underline } else { pills }
    }

    @ViewBuilder private var underline: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                let active = index + 1 == selected
                KSLine(text: item, style: "body-s", weight: .semibold, color: active ? "sem.text.primary" : "sem.text.tertiary")
                    .fixedSize()
                    .frame(maxWidth: .infinity)
                    .frame(height: 34, alignment: .top)
                    .overlay(alignment: .bottom) {
                        if active { Capsule().fill(KinShield.color("sem.surface.brand")).frame(height: 2) }
                    }
                    .modifier(TapEmit(event: events["tap\(index + 1)"]))
            }
        }
        .padding(.top, 8)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) { Rectangle().fill(KinShield.color("sem.border.subtle")).frame(height: 1) }
    }

    @ViewBuilder private var pills: some View {
        let itemWidth = width.map { ($0 - 8) / CGFloat(max(items.count, 1)) }
        let small = size == "S"
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                let active = index + 1 == selected
                HStack(spacing: 6) {
                    KSLine(text: item, style: small ? "body-s" : "caption-l", weight: active || small ? .semibold : .regular, color: active ? "sem.text.primary" : "sem.text.secondary").fixedSize()
                    if dots.contains(item) {
                        Circle().fill(KinShield.color("sem.surface.critical-alt")).frame(width: 8, height: 8)
                    }
                }
                .padding(.horizontal, 12)
                .frame(width: itemWidth, height: small ? 30 : 32)
                .background {
                    if active {
                        RoundedRectangle(cornerRadius: small ? 8 : 16, style: .continuous).fill(KinShield.color("sem.surface.cont"))
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)
                            .shadow(color: .black.opacity(0.05), radius: 1)
                    }
                }
                .modifier(TapEmit(event: events["tap\(index + 1)"]))
            }
        }
        .padding(4)
        .background(RoundedRectangle(cornerRadius: small ? 12 : 20, style: .continuous).fill(KinShield.color("sem.surface.alpha")))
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
    /// "Warning": sem.surface.warning with the warning icon in sem.icon.warning. "Critical":
    /// sem.surface.critical with the same icon in sem.icon.critical.
    var style = "Neutral"

    var body: some View {
        let warning = style == "Warning" || style == "Critical"
        let tone = style == "Critical" ? "critical" : "warning"
        HStack(alignment: .top, spacing: 8) {
            IconView(name: warning ? "ic-line-alert-triangle" : icon, size: 20).foregroundStyle(KinShield.color(warning ? "sem.icon.\(tone)" : "sem.icon.secondary"))
            // The text takes the rest of the row (a Spacer beside it took half and wrapped it early).
            KSLine(text: text, style: "caption-l", lines: nil)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 2)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(KinShield.color(warning ? "sem.surface.\(tone)" : "sem.surface.alpha")))
    }
}

/// ds-link, Size XS (as KinShield's "Restore your plan"): the label in caption-l semibold,
/// sem.text.secondary as measured on the paywall (Type Brand in Figma), with its tap.
struct DSLink: View {
    let label: String
    let event: String?

    var body: some View {
        KSLine(text: label, style: "caption-l", weight: .semibold, color: "sem.text.secondary")
            .fixedSize()
            .padding(4)
            .modifier(TapEmit(event: event))
            .padding(-4)
    }
}
