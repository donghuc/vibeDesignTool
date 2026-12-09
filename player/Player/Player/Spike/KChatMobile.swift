import SwiftUI

// KChat Mobile: the component system of KChat's mobile app (Figma library "KChat - Mobile
// Library"). A product that extends "kchat-mobile" in its product.json draws these components;
// every other product never reaches them, so a KChat component may share a name with a
// Headless one. Colours and text styles come from the product's tokens (TokenStore).

enum KChatMobile {
    static let system = "kchat-mobile"
    /// The phone the screens are drawn for (iPhone 16, as the rest of the library).
    static let screenWidth: CGFloat = 393
    /// The components built so far, by the name screen files use.
    static let names: Set<String> = ["ListChat", "TopNav", "BottomNavigation", "Button", "ListUser"]

    /// A colour by token name (sem.*, comp.*, color.*), from the product's tokens.
    static func color(_ name: String) -> Color {
        TokenStore.color(name) ?? SemColor.all.first { $0.name == name }?.color ?? .clear
    }
}

/// The component systems a product is built on: the "extends" list of its product.json.
enum ComponentSystems {
    nonisolated(unsafe) private static var cache: [String: [String]] = [:]
    private static let lock = NSLock()

    static func of(_ productFolder: URL?) -> [String] {
        guard let productFolder else { return [] }
        lock.lock()
        defer { lock.unlock() }
        if let known = cache[productFolder.path] { return known }
        var found: [String] = []
        if let data = try? Data(contentsOf: productFolder.appendingPathComponent("product.json")),
           let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
           let list = root["extends"] as? [String] {
            found = list
        }
        cache[productFolder.path] = found
        return found
    }
}

private struct ComponentSystemsKey: EnvironmentKey {
    static let defaultValue: [String] = []
}

extension EnvironmentValues {
    /// The component systems of the product being drawn.
    var componentSystems: [String] {
        get { self[ComponentSystemsKey.self] }
        set { self[ComponentSystemsKey.self] = newValue }
    }
}

/// Draws a node with KChat Mobile's own view.
struct KChatMobileNode: View {
    let node: ScreenNode
    let context: RenderContext

    var body: some View {
        switch node.use {
        case "ListChat":
            KCListChat(
                type: context.string(node.props, "type") ?? "single",
                unread: context.bool(node.props, "unread"),
                name: context.string(node.props, "name") ?? "",
                time: context.string(node.props, "time") ?? "",
                message: context.string(node.props, "message") ?? "",
                sender: context.string(node.props, "sender"),
                messageIcon: context.string(node.props, "messageIcon"),
                pinned: context.bool(node.props, "pinned"),
                muted: context.bool(node.props, "muted"),
                count: context.string(node.props, "count"),
                images: [context.string(node.props, "image"), context.string(node.props, "image2"), context.string(node.props, "image3")]
            )
        case "Button":
            KCButton(
                type: context.string(node.props, "type") ?? "Primary",
                size: context.string(node.props, "size") ?? "M",
                intent: context.string(node.props, "intent") ?? "Default",
                label: context.string(node.props, "label"),
                icon: context.string(node.props, "icon"),
                iconOnly: context.bool(node.props, "iconOnly"),
                fullWidth: context.bool(node.props, "fullWidth"),
                disabled: context.bool(node.props, "disabled")
            )
        case "ListUser":
            KCListUser(
                type: context.string(node.props, "type") ?? "default",
                name: context.string(node.props, "name") ?? "",
                handle: context.string(node.props, "handle"),
                image: context.string(node.props, "image"),
                status: context.string(node.props, "status") ?? "none",
                checked: context.bool(node.props, "checked"),
                badge: context.string(node.props, "badge"),
                actionLabel: context.string(node.props, "actionLabel") ?? "Accept",
                events: node.events
            )
        case "TopNav":
            KCTopNav(
                title: context.string(node.props, "title") ?? "",
                image: context.string(node.props, "image"),
                trailIcon: context.string(node.props, "trailIcon") ?? "ic-line-edit-square",
                leadEvent: node.events["tapLead"],
                trailEvent: node.events["tapTrail"]
            )
        case "BottomNavigation":
            KCBottomNavigation(
                active: context.string(node.props, "active") ?? "chats",
                image: context.string(node.props, "image"),
                activitiesCount: context.string(node.props, "activitiesCount"),
                youDot: context.bool(node.props, "youDot"),
                events: node.events
            )
        default:
            UnknownComponent(name: node.use)
        }
    }
}

/// Two soft black shadows, as on the bars' buttons and pills (Figma: drop shadows at 5%).
private extension View {
    func kcSoftShadow(_ large: CGFloat, _ small: CGFloat) -> some View {
        self
            .shadow(color: Color.black.opacity(0.05), radius: large / 2)
            .shadow(color: Color.black.opacity(0.05), radius: small / 2)
    }
}

/// top-nav, Type Chats Tab, Subtype Center Title. Measured on the KChat Homepage (47991:86328),
/// 2026-12-09: 106 high in all, a fade from the base surface at the top to clear at the bottom
/// behind the status bar and the bar; the bar is 56 high from y 50, 16 at the sides: the user's
/// avatar (48, round, 1.5 white edge outside) on the left, the title in subheading-m semibold in
/// the middle, and a 44 round white button with a 20 icon on the right.
struct KCTopNav: View {
    let title: String
    let image: String?
    let trailIcon: String
    let leadEvent: String?
    let trailEvent: String?

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [KChatMobile.color("sem.surface.base"), Color.white.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 106)
                .allowsHitTesting(false)
            ZStack {
                Text(title)
                    .font(.token(TextStyles.subheadingM.family, size: TextStyles.subheadingM.size).weight(.semibold))
                    .tracking(TextStyles.subheadingM.tracking)
                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                    .lineLimit(1)
                    .frame(width: 200, height: 28)
                    .kcSoftShadow(12, 6)
                HStack(spacing: 0) {
                    KCAvatarImage(name: image, size: 48)
                        .overlay(Circle().stroke(KChatMobile.color("sem.border.outer-primary"), lineWidth: 1.5).padding(-0.75))
                        .modifier(TapEmit(event: leadEvent))
                    Spacer(minLength: 0)
                    IconView(name: trailIcon, size: 20)
                        .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(KChatMobile.color("comp.nav.fill")))
                        .kcSoftShadow(6, 2)
                        .modifier(TapEmit(event: trailEvent))
                }
                .padding(.horizontal, 16)
            }
            .frame(height: 56)
            .padding(.top, 50)
        }
        // A screen-wide bar: it sits in an over layer, which gives its children their own size.
        .frame(width: KChatMobile.screenWidth, height: 106, alignment: .top)
    }
}

/// A round picture from the product's images.
private struct KCAvatarImage: View {
    let name: String?
    let size: CGFloat
    var body: some View {
        KCPicture(name: name).frame(width: size, height: size).clipShape(Circle())
    }
}

/// bottom-navigation (older "[KChat] Design System" library). Measured on the KChat Homepage,
/// 2026-12-09: 82 high, fading from clear at the top to white at the bottom; a white pill 361 x
/// 56 (16 from the sides, 2 inside, soft shadows) with four 89.3 wide items: a 30 icon and a
/// hint-m semibold label. The active item has a pale brand fill and the brand colour. The last
/// item is the user's 24 avatar with a white 2 edge and an optional red dot. Figma draws the
/// active icon with a brand gradient; it is drawn in the active colour here.
struct KCBottomNavigation: View {
    let active: String
    let image: String?
    let activitiesCount: String?
    let youDot: Bool
    let events: [String: String]

    private let tabs: [(id: String, label: String, icon: String?)] = [
        ("activities", "Activities", "nav/activities"),
        ("communities", "Communities", "nav/communities"),
        ("chats", "Chats", "nav/chats"),
        ("you", "You", nil),
    ]

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [Color.white.opacity(0), Color.white], startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
            HStack(spacing: 0) {
                ForEach(tabs, id: \.id) { tab in item(tab) }
            }
            .padding(2)
            .background(Capsule().fill(KChatMobile.color("sem.surface.primary")))
            .kcSoftShadow(12, 6)
            .padding(.horizontal, 16)
        }
        .frame(width: KChatMobile.screenWidth, height: 82, alignment: .top)
    }

    private func item(_ tab: (id: String, label: String, icon: String?)) -> some View {
        let on = tab.id == active
        let color = KChatMobile.color(on ? "comp.nav.item-active" : "comp.nav.item")
        return VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                if let icon = tab.icon {
                    IconView(name: icon, size: 30).foregroundStyle(color)
                } else {
                    KCAvatarImage(name: image, size: 24)
                        .overlay(Circle().stroke(KChatMobile.color("sem.border.outer-cont-secondary"), lineWidth: 2).padding(-1))
                        .kcSoftShadow(6, 2)
                        .frame(width: 30, height: 30)
                        .overlay(alignment: .topTrailing) {
                            if youDot {
                                Circle().fill(KChatMobile.color("sem.surface.critical-alt"))
                                    .frame(width: 8, height: 8)
                                    .overlay(Circle().stroke(KChatMobile.color("sem.border.white"), lineWidth: 2).padding(-1))
                                    .offset(x: -3, y: 3)
                            }
                        }
                }
            }
            .frame(width: 30, height: 30)
            .overlay(alignment: .topLeading) {
                if tab.id == "activities", let count = activitiesCount, !count.isEmpty {
                    // Figma: a critical number badge placed over the tab, its left edge 21.5
                    // right of the icon's, 4 above it.
                    KCCountBadge(text: count, fill: "sem.surface.critical-alt", textColor: "sem.text.primary-ist")
                        .offset(x: 21.4, y: -4)
                }
            }
            Text(tab.label)
                .font(.token(TextStyles.hintM.family, size: TextStyles.hintM.size).weight(.semibold))
                .foregroundStyle(color)
                .lineLimit(1)
                .frame(height: 14)
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(Capsule().fill(on ? KChatMobile.color("comp.nav.fill-active") : Color.clear))
        .contentShape(Capsule())
        .modifier(TapEmit(event: events["tap" + tab.id.prefix(1).uppercased() + tab.id.dropFirst()]))
    }
}

/// One line of text that is cut with "..." at the end when it does not fit.
private struct KCLine: View {
    let text: String
    let style: TokenTextStyle
    let weight: Font.Weight
    let color: String

    var body: some View {
        Text(text)
            .font(.token(style.family, size: style.size).weight(weight))
            .tracking(style.tracking)
            .foregroundStyle(KChatMobile.color(color))
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(height: style.lineHeight ?? style.size * 1.3)
    }
}

/// list-chat, Type single, group and community, Unread true and false. Measured on the KChat
/// home page (47991:86328), 2026-12-09: 76 high (12 above and below), the avatar in a 52 white
/// ring, 12 between avatar and text (8 for community), name and time on a 22 line, 2 apart from
/// the message line. Unread: name body-s semibold, message body-s medium, time caption-s medium
/// in the primary text colour, with a dark count badge. Read: name body-s medium, message
/// body-s regular, time caption-s regular in the tertiary colour.
struct KCListChat: View {
    let type: String
    let unread: Bool
    let name: String
    let time: String
    let message: String
    let sender: String?
    let messageIcon: String?
    let pinned: Bool
    let muted: Bool
    let count: String?
    let images: [String?]

    var body: some View {
        HStack(alignment: .center, spacing: type == "community" ? 8 : 12) {
            avatar.frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 12) {
                    KCLine(text: name, style: TextStyles.bodyS, weight: unread ? .semibold : .medium, color: "sem.text.primary")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 4) {
                        // Figma: the secondary icon colour at 30% opacity, set on the instance.
                        if pinned { icon("ic-solid-pin", color: "sem.icon.secondary").opacity(0.3) }
                        if muted { icon("ic-solid-volume-slash-alt", color: "sem.icon.secondary").opacity(0.3) }
                        KCLine(text: time, style: TextStyles.captionS, weight: unread ? .medium : .regular,
                               color: unread ? "sem.text.primary" : "sem.text.tertiary")
                            .fixedSize()
                    }
                }
                .frame(height: 22)
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        // Figma: the tertiary icon colour at 70% opacity, set on the instance.
                        if let messageIcon, !messageIcon.isEmpty { icon(messageIcon, color: "sem.icon.tertiary").opacity(0.7) }
                        KCLine(text: (sender ?? "") + message, style: TextStyles.bodyS, weight: unread ? .medium : .regular, color: "sem.text.secondary")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if let count, !count.isEmpty { KCCountBadge(text: count) }
                }
                .frame(height: 20)
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func icon(_ name: String, color: String) -> some View {
        IconView(name: name, size: 16).foregroundStyle(KChatMobile.color(color))
    }

    @ViewBuilder private var avatar: some View {
        switch type {
        case "community": KCCommunityAvatar(image: images[0])
        case "group": KCRing { KCGroupAvatar(images: images) }
        default: KCRing { KCPicture(name: images[0]).frame(width: 48, height: 48).clipShape(Circle()) }
        }
    }
}

/// The 2 pt white ring round a 48 avatar (avatar-wrap).
private struct KCRing<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        content()
            .padding(2)
            .background(Circle().fill(KChatMobile.color("sem.surface.primary")))
    }
}

/// A picture from the product's images folder, filling its frame; grey when it is missing.
private struct KCPicture: View {
    let name: String?
    @Environment(\.productFolder) private var productFolder
    var body: some View {
        #if canImport(UIKit)
        if let loaded = loadProductImage(name, in: productFolder) {
            Image(uiImage: loaded).resizable().scaledToFill()
        } else {
            KChatMobile.color("sem.surface.tertiary")
        }
        #else
        KChatMobile.color("sem.surface.tertiary")
        #endif
    }
}

/// avatarGroup, Type grid, Size 48: three pictures in a circle, one on the left half and two
/// stacked on the right, with a white gap of about 1.2 between them.
private struct KCGroupAvatar: View {
    let images: [String?]
    var body: some View {
        ZStack(alignment: .topLeading) {
            KChatMobile.color("sem.surface.primary")
            KCPicture(name: images[0]).frame(width: 23.6, height: 48).clipped()
            KCPicture(name: images.count > 1 ? images[1] : nil).frame(width: 23.2, height: 23.4).clipped().offset(x: 24.8, y: 0)
            KCPicture(name: images.count > 2 ? images[2] : nil).frame(width: 23.2, height: 23.4).clipped().offset(x: 24.8, y: 24.6)
        }
        .frame(width: 48, height: 48)
        .clipShape(Circle())
    }
}

/// The community avatar: a square picture (radius 12, white 1 pt edge) on two tilted cards,
/// with a small brand-coloured badge holding the group icon at the bottom right.
private struct KCCommunityAvatar: View {
    let image: String?
    var body: some View {
        ZStack(alignment: .topLeading) {
            card(width: 42.7, height: 41.8, fill: "sem.surface.active")
                .rotationEffect(.degrees(-11))
                .position(x: 16.25, y: 28.34)
            card(width: 45.3, height: 45.3, fill: "sem.surface.tertiary")
                .rotationEffect(.degrees(-5))
                .position(x: 21.13, y: 26.89)
            KCPicture(name: image)
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1))
                .position(x: 26, y: 26)
            IconView(name: "ic-solid-user-group-alt", size: 14)
                .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                .frame(width: 20, height: 20)
                .background(Circle().fill(KChatMobile.color("sem.surface.brand")))
                .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1))
                .position(x: 42, y: 42)
        }
        .frame(width: 52, height: 52)
    }

    private func card(width: CGFloat, height: CGFloat, fill: String) -> some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(KChatMobile.color(fill))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1))
            .frame(width: width, height: height)
    }
}

/// badges, Type number, Size XS, Class gray, Fill solid: 18 high, at least 18 wide, 2 at the
/// sides, the number in caption-s medium.
private struct KCCountBadge: View {
    let text: String
    var fill = "sem.surface.primary-inv"
    var textColor = "sem.text.primary-inv"
    var body: some View {
        Text(text)
            .font(.token(TextStyles.captionS.family, size: TextStyles.captionS.size).weight(.medium))
            .foregroundStyle(KChatMobile.color(textColor))
            .lineLimit(1)
            .padding(.horizontal, 2)
            .frame(minWidth: 18, minHeight: 18, maxHeight: 18)
            .background(Capsule().fill(KChatMobile.color(fill)))
            .fixedSize()
    }
}


/// button (Mobile Library). Measured on the Invite page, 2026-12-09. Fully round. L 48 high,
/// 16 at the sides, body-s semibold; M 40, 16 at the sides; S 32, 12 at the sides, caption-m
/// semibold. Icon only: a square of the height with a 20 icon (24 for L). Types: Primary (brand
/// fill, white text), Secondary (dark fill, light text), Gray (white with a soft shadow, dark
/// text), White (white with a soft shadow, for icons), Ghost (no fill), Critical (pale red fill,
/// red text) and Link (text only; red with intent Critical). Not built: XS, XL, Outline,
/// Success, Secondary-Alt, the brand-gradient Primary of the sign-up screens.
struct KCButton: View {
    let type: String
    let size: String
    let intent: String
    let label: String?
    let icon: String?
    let iconOnly: Bool
    let fullWidth: Bool
    let disabled: Bool

    private var height: CGFloat { size == "L" ? 48 : size == "S" ? 32 : 40 }
    private var side: CGFloat { size == "S" ? 12 : 16 }
    private var iconSize: CGFloat { iconOnly ? (size == "L" ? 24 : 20) : (size == "S" ? 16 : 20) }
    private var style: TokenTextStyle { size == "S" ? TextStyles.captionM : TextStyles.bodyS }

    private var contentColor: String {
        switch type {
        case "Primary": return "sem.text.primary-ist"
        case "Secondary": return "sem.text.primary-inv"
        case "Critical": return "sem.text.critical"
        case "Link": return intent == "Critical" ? "sem.text.critical" : "sem.text.brand"
        default: return intent == "Critical" ? "sem.text.critical" : "sem.text.primary"
        }
    }

    var body: some View {
        let color = KChatMobile.color(contentColor)
        HStack(spacing: size == "S" ? 4 : 8) {
            if let icon, !icon.isEmpty {
                IconView(name: icon, size: iconSize).foregroundStyle(color)
            }
            if !iconOnly, let label, !label.isEmpty {
                Text(label)
                    .font(.token(style.family, size: style.size).weight(.semibold))
                    .foregroundStyle(color)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, iconOnly || type == "Link" ? 0 : side)
        .frame(width: iconOnly ? height : nil, height: height)
        .frame(maxWidth: fullWidth ? .infinity : nil)
        // A button keeps its label whole: in a row it takes its own width, never less.
        .fixedSize(horizontal: !fullWidth, vertical: false)
        .background(background)
        .opacity(disabled ? 0.4 : 1)
    }

    @ViewBuilder private var background: some View {
        switch type {
        case "Primary": Capsule().fill(KChatMobile.color("comp.button.primary.fill"))
        case "Secondary": Capsule().fill(KChatMobile.color("sem.surface.primary-inv"))
        case "Critical": Capsule().fill(KChatMobile.color("comp.button.secondary-critical.fill"))
        case "Gray": Capsule().fill(KChatMobile.color("sem.surface.base-alt")).kcSoftShadow(6, 2)
        case "White": Capsule().fill(KChatMobile.color("comp.button.white.fill")).kcSoftShadow(6, 2)
        default: Color.clear
        }
    }
}

/// checkbox, Circle: 20, brand fill with a white tick when checked, white with a 1 pt border
/// when not; 30% opacity when disabled.
private struct KCCheckbox: View {
    let checked: Bool
    var body: some View {
        ZStack {
            if checked {
                Circle().fill(KChatMobile.color("sem.surface.brand"))
                IconView(name: "ic-line-check", size: 14).foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
            } else {
                Circle().fill(KChatMobile.color("sem.surface.primary"))
                    .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.bold"), lineWidth: 1))
            }
        }
        .frame(width: 20, height: 20)
    }
}

/// tag, icon only, no fill: a 16 icon in a 24 (xs, radius 12) or 32 (sm, radius 14) box.
private struct KCIconTag: View {
    let icon: String
    let box: CGFloat
    var body: some View {
        IconView(name: icon, size: 16)
            .foregroundStyle(KChatMobile.color("sem.icon.primary"))
            .frame(width: box, height: box)
            .contentShape(RoundedRectangle(cornerRadius: box == 24 ? 12 : 14))
    }
}

/// list-user, Direction horizontal, Size medium. Measured on the Invite page, 2026-12-09: 68
/// high, the avatar in a 52 white ring (44 ring and 40 avatar for 2-actions), 12 to the text:
/// name body-s medium, the handle caption-m regular in the tertiary colour at 80% opacity, 16
/// to the trailing part. Types: default (an optional label badge such as Admin), selection
/// (a round checkbox), action (a "more" tag) and 2-actions (a Primary S button and a close tag).
/// Not built: the vertical and small directions.
struct KCListUser: View {
    let type: String
    let name: String
    let handle: String?
    let image: String?
    let status: String
    let checked: Bool
    let badge: String?
    let actionLabel: String
    let events: [String: String]

    var body: some View {
        let small = type == "2-actions"
        HStack(spacing: 12) {
            KCRing { KCPicture(name: image).frame(width: small ? 40 : 48, height: small ? 40 : 48).clipShape(Circle()) }
                .overlay(alignment: .bottomTrailing) {
                    if status == "online" || status == "offline" {
                        // Figma status-badge: green when online, the quaternary grey when away.
                        Circle().fill(KChatMobile.color(status == "online" ? "sem.icon.success" : "sem.icon.quaternary"))
                            .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 3))
                            .frame(width: 14, height: 14)
                    }
                }
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 0) {
                    KCLine(text: name, style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                    if let handle, !handle.isEmpty {
                        KCLine(text: handle, style: TextStyles.captionM, weight: .regular, color: "sem.text.tertiary").opacity(0.8)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                trailing
            }
        }
        .frame(height: 68)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var trailing: some View {
        switch type {
        case "selection":
            KCCheckbox(checked: checked).modifier(TapEmit(event: events["toggle"]))
        case "action":
            KCIconTag(icon: "ic-line-dots-horizontal", box: 24).modifier(TapEmit(event: events["more"]))
        case "2-actions":
            HStack(spacing: 6) {
                KCButton(type: "Primary", size: "S", intent: "Default", label: actionLabel, icon: nil, iconOnly: false, fullWidth: false, disabled: false)
                    .modifier(TapEmit(event: events["accept"]))
                KCIconTag(icon: "ic-line-x-mark", box: 32).modifier(TapEmit(event: events["dismiss"]))
            }
        default:
            if let badge, !badge.isEmpty {
                Text(badge)
                    .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size))
                    .foregroundStyle(KChatMobile.color("sem.text.secondary"))
                    .lineLimit(1)
                    .padding(.horizontal, 6)
                    .frame(height: 20)
                    .background(Capsule().fill(KChatMobile.color("sem.surface.secondary")))
                    .fixedSize()
            }
        }
    }
}
