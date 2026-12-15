// First pass at the real design system components used by the KinSense map sheet.
// Measurements come from the Figma frame (node 27673:113438), read on 2026-12-02.
// Where KinSense differs from the library component, the value comes at run time from
// KinSense's override file (products/kinsense/overrides/components.json) or from a node's
// own "overrides"; the defaults written here are the library's.
// Icons are drawn from the product's icon packs (see IconPack.swift).

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Two soft shadows with no offset: the token "shadow/center/200".
struct CenterShadow200: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: SemColor.effectShadow, radius: 4)
            .shadow(color: SemColor.effectShadow, radius: 2)
    }
}

struct DSText: View {
    let text: String
    let style: TokenTextStyle
    let weight: Font.Weight
    /// "start", "center" or "end".
    var align: String = "start"
    /// Text that runs over several lines. One line otherwise.
    var wrap: Bool = false
    var nodeOverrides: [String: JSONValue] = [:]
    @Environment(\.componentOverrides) private var overrides

    private var alignment: Alignment {
        align == "center" ? .center : (align == "end" ? .trailing : .leading)
    }

    var body: some View {
        let color = overrides.color("Text", "color", node: nodeOverrides) ?? SemColor.textPrimary
        Group {
            if wrap {
                Text(text)
                    .tokenParagraph(style, weight: weight)
                    .multilineTextAlignment(align == "center" ? .center : (align == "end" ? .trailing : .leading))
            } else {
                Text(text)
                    .tokenText(style, weight: weight)
            }
        }
        .foregroundStyle(color)
        .frame(maxWidth: .infinity, alignment: alignment)
    }
}

/// ds-section-title, Size=S, title only: one line in subheading/m semibold.
/// Measured on Family details, 2026-12-04. Size M, the subtitle and the trail are not built yet.
struct DSSectionTitle: View {
    let title: String
    /// "S" (ds-section-title Size=S, KinShield's settings cards): caption-m semibold in the
    /// tertiary colour, 8 above and below. Without it, the large title KinSense's screens use.
    var size: String? = nil

    var body: some View {
        if size == "S" {
            Text(title)
                .tokenText(TextStyles.captionM, weight: .semibold)
                .foregroundStyle(SemColor.textTertiary)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            Text(title)
                .tokenText(TextStyles.subheadingM, weight: .semibold)
                .foregroundStyle(SemColor.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct DSButton: View {
    let type: String
    let size: String
    let label: String?
    let iconOnly: Bool
    let leadIcon: String?
    let trailIcon: String?
    /// An instance override: the size of the icon beside the label (Figma: 24 on the Welcome
    /// screen's language button, where the Player's own rule gives 20).
    var iconSizeOverride: CGFloat? = nil
    /// An instance override from the screen file. The library button is a full pill.
    var radiusOverride: CGFloat? = nil
    /// Fills the width it is given (Figma: the button is set to fill its container).
    var fullWidth: Bool = false
    /// An instance override: KinSense fades a button to 0.3 where it cannot be used yet.
    var opacityOverride: Double? = nil
    /// Instance overrides of the button's fill and of its label and icon colour.
    var fillOverride: Color? = nil
    var contentOverride: Color? = nil
    /// An instance override: a 1 pt border in this colour (the chosen tab on the map's sheet).
    var strokeOverride: Color? = nil

    private var height: CGFloat {
        switch size {
        case "XS": return 24
        case "S": return 32
        case "L": return 48
        case "XL": return 56
        default: return 40
        }
    }
    /// An icon beside a label is 20 at size M and below (Figma: "Show less", 123 wide); alone it is 24.
    /// Alone it is 20 at sizes XS and S (Figma: the 32 chevron button of a place row).
    private var iconSize: CGFloat { iconSizeOverride ?? baseIconSize }
    private var baseIconSize: CGFloat { size == "XS" || size == "S" || (!iconOnly && compact) ? 20 : 24 }
    private var isWhite: Bool { type.hasPrefix("White") }
    private var isGhost: Bool { type.hasPrefix("Ghost") }
    private var isOutline: Bool { type.hasPrefix("Outline") }
    private var fill: Color {
        if let fillOverride { return fillOverride }
        // A product's own fill for this type (KinShield: "fillPrimary": "comp.button.primary.fill").
        if let own = overrides.color("Button", "fill" + type.replacingOccurrences(of: "-", with: "")) { return own }
        if isWhite { return SemColor.surfaceBaseAlt }
        if isGhost || isOutline { return Color.clear }
        // Figma: comp/button/secondary/fill is #070806 at 10%, comp/button/critical/fill #FF917C.
        if type == "Secondary" { return Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.1) }
        if type == "Critical" { return Color(.sRGB, red: 1, green: 145 / 255, blue: 124 / 255, opacity: 1) }
        // Primary-Alt: the dark button (#070806), with light content. Measured on the paywall's notices, 2026-12-07.
        if type == "Primary-Alt" { return Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 1) }
        // Figma: comp/button/primary/fill, #C6EB6E. Same value as sem.accent.brand.subtler;
        // component tokens are not generated yet (task F-13).
        return SemColor.accentBrandSubtler
    }
    /// Size M and smaller use the smaller label style and tighter sides (Figma: 12, text action/m).
    private var compact: Bool { size != "L" && size != "XL" }
    private var content: Color {
        contentOverride
            ?? overrides.color("Button", "content" + type.replacingOccurrences(of: "-", with: ""))
            ?? (type == "Primary-Alt" ? SemColor.textPrimaryInv : SemColor.textPrimary)
    }
    /// A product override "smallSizes": "library" draws XS and S as the Headless library measures
    /// them (KinShield, 2026-12-14): XS 8 + 4 at the sides with action/xs, S 10 + 6 with action/s.
    /// Without it XS and S share M's sides and label (KinSense, as measured on its screens).
    private var librarySmall: Bool { (size == "XS" || size == "S") && overrides.value("Button", "smallSizes")?.stringValue == "library" }
    private var labelStyle: TokenTextStyle {
        if librarySmall { return size == "XS" ? TextStyles.actionXs : TextStyles.actionS }
        return size == "XL" ? TextStyles.actionXl : (compact ? TextStyles.actionM : TextStyles.actionL)
    }
    private var labelSide: CGFloat { librarySmall ? (size == "XS" ? 4 : 6) : Spacing.s8 }
    private var side: CGFloat {
        if librarySmall { return size == "XS" ? 8 : 10 }
        return size == "XL" ? Spacing.s20 : (compact ? Spacing.s12 : Spacing.s16)
    }
    /// A product override "whiteEdge": false leaves the White buttons without their edge and
    /// shadow (KinShield's settings and Manage buttons are plain white).
    private var whiteEdge: Bool {
        if case .bool(false)? = overrides.value("Button", "whiteEdge") { return false }
        return isWhite
    }
    /// The library button is a full pill. A product may give sizes L and XL their own radius.
    private var radius: CGFloat {
        if let radiusOverride { return radiusOverride }
        if size == "L" || size == "XL", let large = overrides.length("Button", "radiusLarge") { return large }
        return height / 2
    }
    @Environment(\.componentOverrides) private var overrides

    var body: some View {
        HStack(spacing: 0) {
            if let leadIcon {
                IconView(name: leadIcon, size: iconSize)
            }
            if !iconOnly, let label {
                Text(label)
                    .tokenText(labelStyle, weight: .semibold)
                    .padding(.horizontal, labelSide)
            }
            if let trailIcon {
                IconView(name: trailIcon, size: iconSize)
            }
        }
        .foregroundStyle(content)
        .padding(.horizontal, iconOnly ? 0 : side)
        .frame(width: iconOnly ? height : nil, height: height)
        .frame(maxWidth: fullWidth && !iconOnly ? .infinity : nil)
        .background(fill)
        .clipShape(RoundedRectangle(cornerRadius: radius))
        .overlay(
            RoundedRectangle(cornerRadius: radius)
                .stroke(strokeOverride ?? overrides.color("Button", "stroke" + type.replacingOccurrences(of: "-", with: "")) ?? SemColor.borderBase, lineWidth: strokeOverride != nil || whiteEdge || isOutline ? 1 : 0)
        )
        .modifier(ShadowIf(active: whiteEdge))
        .opacity(opacityOverride ?? 1)
    }
}

struct ShadowIf: ViewModifier {
    let active: Bool

    func body(content: Content) -> some View {
        if active {
            content.modifier(CenterShadow200())
        } else {
            content
        }
    }
}

struct DSBadge: View {
    let label: String
    /// "L": 13/18 semibold, 10 at the sides and 4 above and below (26 high), radius 4, a 2 pt
    /// border inside the edge. Measured on the plan badges of Family details, 2026-12-07.
    var size: String = "M"
    var nodeOverrides: [String: JSONValue] = [:]
    @Environment(\.componentOverrides) private var overrides

    var body: some View {
        if size == "L" {
            Text(label)
                .tokenText(TextStyles.actionS, weight: .semibold)
                .foregroundStyle(overrides.color("Badge", "text", node: nodeOverrides) ?? SemColor.textPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(overrides.color("Badge", "fill", node: nodeOverrides) ?? SemColor.accentBrandSubtlest)
                .clipShape(RoundedRectangle(cornerRadius: Radius.r4))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.r4)
                        .strokeBorder(overrides.color("Badge", "stroke", node: nodeOverrides) ?? SemColor.accentBrandSubtle, lineWidth: 2)
                )
        } else {
            Text(label)
                .tokenText(TextStyles.captionL, weight: .medium)
                .foregroundStyle(BrandColor.brand950)
                .padding(.horizontal, Spacing.s8)
                .background(SemColor.accentBrandSubtle)
                .clipShape(RoundedRectangle(cornerRadius: Radius.r4))
        }
    }
}

struct DSAvatar: View {
    let size: CGFloat
    let initials: String
    /// Name of a picture in the product's "images" folder, without the file ending.
    var image: String? = nil
    var nodeOverrides: [String: JSONValue] = [:]
    @Environment(\.productFolder) private var productFolder
    @Environment(\.componentOverrides) private var overrides

    var body: some View {
        Circle()
            .fill(overrides.color("Avatar", "fill", node: nodeOverrides) ?? SemColor.surfaceTertiary)
            .frame(width: size, height: size)
            .overlay(
                Text(initials)
                    .font(.custom("Brygada 1918", fixedSize: size / 2).weight(.bold))
                    .foregroundStyle(overrides.color("Avatar", "text", node: nodeOverrides) ?? SemColor.textPrimary)
            )
            .overlay(picture)
            .clipShape(Circle())
            .overlay(Circle().stroke(SemColor.borderSubtle, lineWidth: 0.5))
    }

    /// The picture covers the initials when its file is found; otherwise the initials stay.
    @ViewBuilder private var picture: some View {
        #if canImport(UIKit)
        if let loaded = loadProductImage(image, in: productFolder) {
            Image(uiImage: loaded)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
        }
        #endif
    }
}

#if canImport(UIKit)
/// Reads "<product>/images/<name>" with a .jpeg, .jpg or .png ending.
/// Pictures read from disk, kept by path and checked against the file's modification date, so a
/// list of avatars is not decoded again on every redraw while a changed picture still reloads.
private final class ProductImageCache: @unchecked Sendable {
    static let shared = ProductImageCache()
    private var entries: [String: (stamp: Date, image: UIImage)] = [:]
    private let lock = NSLock()

    func image(at path: String) -> UIImage? {
        guard let stamp = (try? FileManager.default.attributesOfItem(atPath: path))?[.modificationDate] as? Date else { return nil }
        lock.lock()
        if let entry = entries[path], entry.stamp == stamp { lock.unlock(); return entry.image }
        lock.unlock()
        guard let image = UIImage(contentsOfFile: path) else { return nil }
        lock.lock()
        entries[path] = (stamp, image)
        lock.unlock()
        return image
    }
}

func loadProductImage(_ name: String?, in productFolder: URL?) -> UIImage? {
    guard let name, !name.isEmpty, let productFolder else { return nil }
    let folder = productFolder.appendingPathComponent("images")
    // In dark mode a picture made for it is used when there is one: "<name>-dark"
    // (system/keyboard-alphabetic -> system/keyboard-alphabetic-dark). A name ending in "-light"
    // stays light on purpose (a dark screen that shows the light keyboard, as its Figma frame does).
    var candidates: [String] = []
    if TokenStore.appearance == "dark" { candidates.append(name + "-dark") }
    candidates.append(name)
    for candidate in candidates {
        let base = folder.appendingPathComponent(candidate)
        for ending in ["jpeg", "jpg", "png"] {
            if let image = ProductImageCache.shared.image(at: base.appendingPathExtension(ending).path) { return image }
        }
    }
    return nil
}
#endif

/// ds-nav-top, Multi-Lines Title=False, Stacked=False (the only variant the finished KinSense
/// pages use, 267 times). Measurements from three instances, read 2026-12-04: a 40 pt status
/// bar area, then a 54 pt row: lead button 40, title area 44 high with 8 padding, trail slot.
struct DSNavTop<Trail: View>: View {
    let title: String
    let subtitle: String?
    let statusBar: Bool
    /// Icon of the round button at the start, or nil for no button.
    let leadIcon: String?
    /// What a tap on the lead button emits while a flow is played; "back" when the screen names none.
    var leadEvent: String? = nil
    @ViewBuilder let trail: () -> Trail

    var body: some View {
        VStack(spacing: 0) {
            if statusBar {
                Color.clear.frame(height: 40)
            }
            HStack(spacing: -4) {
                if let leadIcon {
                    DSButton(type: "White-Secondary", size: "M", label: nil, iconOnly: true, leadIcon: leadIcon, trailIcon: nil)
                        .modifier(TapEmit(event: leadEvent ?? "back"))
                }
                VStack(alignment: .leading, spacing: 0) {
                    if !title.isEmpty {
                        Text(title)
                            .tokenText(TextStyles.bodyL, weight: .semibold)
                            .foregroundStyle(SemColor.textPrimary)
                    }
                    if let subtitle {
                        Text(subtitle)
                            .tokenText(TextStyles.captionM, weight: .regular)
                            .foregroundStyle(SemColor.textTertiary)
                    }
                }
                .padding(Spacing.s8)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                HStack(spacing: Spacing.s8) {
                    trail()
                }
            }
            .padding(.top, Spacing.s2)
            .padding(.bottom, Spacing.s8)
            .padding(.horizontal, Spacing.s12)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Two soft shadows with no offset, twice the size of CenterShadow200 (Figma: 16 and 8, at 5%).
struct CenterShadow300: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: SemColor.effectShadow, radius: 8)
            .shadow(color: SemColor.effectShadow, radius: 4)
    }
}

/// ds-avatar-location, Count=1: an avatar in a white ring with a pointer below.
/// Measurements from the Figma instance on the map screen, read 2026-12-03.
struct DSAvatarLocation: View {
    let initials: String
    let image: String?

    var body: some View {
        ZStack(alignment: .topLeading) {
            IconView(name: "asset-avatar-location-pointer", size: 10, boxWidth: 10.93)
                .foregroundStyle(SemColor.surfaceCont)
                .offset(x: 22.53, y: 52)
            Circle()
                .fill(SemColor.surfaceCont)
                .frame(width: 56, height: 56)
            DSAvatar(size: 48, initials: initials, image: image)
                .offset(x: 4, y: 4)
        }
        .frame(width: 56, height: 56, alignment: .topLeading)
        .compositingGroup()
        .modifier(CenterShadow300())
    }
}

/// KinSense local component: a drop-shaped map pin holding an avatar. In Figma each pin is a
/// group of loose vectors; positions below are from "Group 18" on the map screen (2026-12-03).
struct KSMapPin: View {
    let initials: String
    let image: String?
    /// Icon name of the status picture at the top right, or nil for none.
    let status: String?
    /// Instance overrides; "fill" is the colour behind the picture (white for a place's picture
    /// with a see-through background).
    var nodeOverrides: [String: JSONValue] = [:]

    var body: some View {
        ZStack(alignment: .topLeading) {
            Ellipse()
                .fill(SemColor.surfaceAlphaBolder)
                .frame(width: 46, height: 16)
                .offset(x: 5, y: 59)
            ZStack(alignment: .topLeading) {
                IconView(name: "map/pin-56", size: 66, boxWidth: 56)
                DSAvatar(size: 48, initials: initials, image: image, nodeOverrides: nodeOverrides)
                    .offset(x: 4, y: 4)
            }
            .compositingGroup()
            .modifier(CenterShadow300())
            if let status {
                IconView(name: status, size: 32)
                    .offset(x: 52, y: 0)
            }
        }
        .frame(width: 56, height: 75, alignment: .topLeading)
    }
}

/// ds-input-inline, Size L, as used for the invite code: the value with a line under it and
/// an icon after it, centred. Measurements from the Figma frame, read 2026-12-02.
/// ds-input-inline, Size=L. Library: the value in body/l, no box. With "focus" a 1.5 line in the
/// brand colour runs under the whole field; with "clear" a round clear button follows the value,
/// which then sits centred in the space left. Measured on Edit nickname, 2026-12-04.
/// The map screen restyles one instance (value style, a line under the value only, side
/// padding); those are overrides.
struct DSInputInline: View {
    let value: String
    let trailIcon: String?
    var focus: Bool = false
    var clear: Bool = false
    /// Shown in the quaternary text colour while the value is empty (Figma: Filled=False).
    var placeholder: String? = nil
    /// What the clear button and the icon after the value emit while a flow is played.
    var clearEvent: String? = nil
    var trailEvent: String? = nil
    var nodeOverrides: [String: JSONValue] = [:]
    @Environment(\.componentOverrides) private var overrides
    /// While a flow is played the value is a real text field: it can be typed into, and the
    /// system keyboard comes up. What is typed lives only in the play; the screen file is not changed.
    @Environment(\.playEmit) private var playEmit
    @State private var typed: String? = nil
    @FocusState private var typing: Bool

    @ViewBuilder private func valueView(style: TokenTextStyle, weight: Font.Weight) -> some View {
        if playEmit != nil {
            TextField("", text: Binding(get: { typed ?? value }, set: { typed = $0 }), prompt: Text(placeholder ?? "").foregroundStyle(SemColor.textQuaternary))
                .font(.token(style.family, size: style.size).weight(weight))
                .multilineTextAlignment(.center)
                .autocorrectionDisabled()
                .tint(SemColor.borderBrand)
                .focused($typing)
                .fixedSize(horizontal: !clear, vertical: false)
                .frame(height: style.lineHeight ?? style.size * 1.3)
        } else {
            Text(value.isEmpty ? (placeholder ?? "") : value)
                .tokenText(style, weight: weight)
        }
    }

    var body: some View {
        let style = resolveTextStyle(overrides.value("InputInline", "valueStyle", node: nodeOverrides)) ?? TextStyles.bodyL
        let weight = overrides.value("InputInline", "valueWeight", node: nodeOverrides).map { resolveWeight($0) } ?? .regular
        HStack(spacing: Spacing.s12) {
            HStack(spacing: Spacing.s8) {
                valueView(style: style, weight: weight)
                    .foregroundStyle(value.isEmpty && playEmit == nil ? SemColor.textQuaternary : (overrides.color("InputInline", "valueColor", node: nodeOverrides) ?? SemColor.textPrimary))
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(overrides.color("InputInline", "underlineColor", node: nodeOverrides) ?? Color.clear)
                            .frame(height: 1)
                            .offset(y: 0.5)
                    }
                    .overlay(alignment: value.isEmpty ? .leading : .trailing) {
                        // The caret, as Figma draws it: a 22 pt line in the brand colour after the value
                        // (before the placeholder when there is no value yet).
                        // A played field shows the system's own caret instead.
                        if focus && playEmit == nil {
                            Rectangle().fill(SemColor.borderBrand).frame(width: 1, height: 22).offset(x: value.isEmpty ? -1 : 1)
                        }
                    }
                    .frame(maxWidth: clear ? .infinity : nil)
                if clear {
                    IconView(name: "ic-line-x-mark", size: 16)
                        .foregroundStyle(SemColor.iconPrimary)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(SemColor.surfaceAlpha))
                        .contentShape(Circle())
                        .onTapGesture {
                            guard let playEmit else { return }
                            typed = ""
                            if let clearEvent { playEmit(clearEvent) }
                        }
                }
            }
            if let trailIcon {
                IconView(name: trailIcon, size: overrides.length("InputInline", "trailIconSize", node: nodeOverrides) ?? 20)
                    .foregroundStyle(SemColor.iconPrimary)
                    .modifier(TapEmit(event: trailEvent))
            }
        }
        .onAppear { if playEmit != nil && focus { typing = true } }
        .padding(.horizontal, overrides.length("InputInline", "paddingHorizontal", node: nodeOverrides) ?? 0)
        .frame(height: 48)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) {
            if focus {
                Rectangle().fill(SemColor.borderBrand).frame(height: 1.5).offset(y: 0.75)
            } else if let rest = overrides.color("InputInline", "lineColor", node: nodeOverrides) {
                // The line under a field that is not being typed in, when the screen gives one
                // (the Set name screens: #070806 at 10%).
                Rectangle().fill(rest).frame(height: 1).offset(y: 0.5)
            }
        }
    }
}

/// The iOS system alert, as Figma draws it on the permission prompts: a scrim, a 270 pt box
/// (radius 14, #f2f2f2), a centred title (17 semibold) and message (13), then the actions in
/// blue (17), side by side or one under another, 44 high with hairlines between. Not a design
/// system component. Measured on the Onboarding permission prompts, 2026-12-07.
struct DSSystemAlert: View {
    let title: String
    let message: String?
    let actions: [String]
    var vertical: Bool = false
    var events: [String?] = []
    @Environment(\.playEmit) private var playEmit

    private let line = Color(.sRGB, red: 60 / 255, green: 60 / 255, blue: 67 / 255, opacity: 0.36)
    private let blue = Color(.sRGB, red: 0, green: 122 / 255, blue: 1, opacity: 1)

    private func action(_ index: Int) -> some View {
        Text(actions[index])
            .font(.system(size: 17))
            .foregroundStyle(blue)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .contentShape(Rectangle())
            .onTapGesture {
                if let playEmit, index < events.count, let event = events[index] { playEmit(event) }
            }
    }

    var body: some View {
        ZStack {
            DSScrim()
            VStack(spacing: 0) {
                VStack(spacing: 2) {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .lineSpacing(2)
                        .multilineTextAlignment(.center)
                    if let message {
                        Text(message)
                            .font(.system(size: 13))
                            .lineSpacing(2)
                            .multilineTextAlignment(.center)
                    }
                }
                .foregroundStyle(Color.black)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16)
                .padding(.top, 18)
                .padding(.bottom, 17)
                Rectangle().fill(line).frame(height: 0.5)
                if vertical {
                    ForEach(actions.indices, id: \.self) { index in
                        if index > 0 { Rectangle().fill(line).frame(height: 0.5) }
                        action(index)
                    }
                } else {
                    HStack(spacing: 0) {
                        ForEach(actions.indices, id: \.self) { index in
                            if index > 0 { Rectangle().fill(line).frame(width: 0.5, height: 44) }
                            action(index)
                        }
                    }
                }
            }
            .frame(width: 270)
            .background(Color(.sRGB, red: 242 / 255, green: 242 / 255, blue: 242 / 255, opacity: 0.94))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

/// ds-modal, Type=Loading: the scrim and a 100 pt box (radius 16) with a ring that is partly
/// drawn. Measured by eye on Set name / Saving, 2026-12-07; the ring does not turn.
struct DSLoading: View {
    var body: some View {
        ZStack {
            DSScrim()
            RoundedRectangle(cornerRadius: Radius.r16)
                .fill(SemColor.surfaceTertiary)
                .frame(width: 100, height: 100)
                .overlay(
                    ZStack {
                        Circle().stroke(SemColor.accentBrandSubtlest, lineWidth: 4)
                        Circle()
                            .trim(from: 0, to: 0.3)
                            .stroke(SemColor.accentBrandBase, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    .frame(width: 44, height: 44)
                )
        }
    }
}

/// ds-buttom-dock, Button Vertical=False: a row of buttons, 12 apart. Library padding is
/// 12 on top and 20 on the other sides. Buttons set to full width share the row equally.
struct DSButtonDock<Buttons: View>: View {
    var vertical: Bool = false
    var insets: EdgeInsets = EdgeInsets(top: 12, leading: 20, bottom: 20, trailing: 20)
    /// Space between what the dock holds (12 in the library; the paywall's dock has 20).
    var gap: CGFloat = Spacing.s12
    /// The dock of a whole screen: white, shadow/up/100, 20 around its content and 20 more below
    /// for the home indicator. Measured on the paywall, 2026-12-07.
    var surface: Bool = false
    @ViewBuilder let buttons: () -> Buttons

    var body: some View {
        Group {
            if vertical {
                VStack(spacing: gap) { buttons() }
            } else {
                HStack(spacing: gap) { buttons() }
            }
        }
        .padding(surface ? EdgeInsets(top: 20, leading: 20, bottom: 40, trailing: 20) : insets)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .background {
            if surface {
                SemColor.surfaceBaseAlt
                    .shadow(color: SemColor.effectShadow, radius: 2, x: 0, y: -2)
                    .shadow(color: SemColor.effectShadow, radius: 1)
            }
        }
    }
}

/// ds-scrim: the dark layer behind a modal or a sheet. Fills the screen.
struct DSScrim: View {
    var body: some View {
        SemColor.surfaceScrim
    }
}

/// ds-modal, Type=Dialog and Dialog-Simple: a scrim over the whole screen and a white box,
/// radius 16, 24 from the sides, centred top to bottom. Dialog-Simple shows the description
/// (body/l, secondary colour) with 24 around and its buttons with 24 around; Dialog shows the
/// screen file's own content with 20 above and 24 at the sides, and its buttons with 20 above
/// and below. Measured on Remove member and Edit nickname, 2026-12-04. Not built: the title,
/// the image, the close button, and the Promotional and Loading types.
struct DSModal<Content: View, Buttons: View>: View {
    let type: String
    let text: String?
    /// What a tap on the scrim emits while a flow is played; "dismiss" when the screen names none.
    var scrimEvent: String? = nil
    /// The buttons one under another, each as wide as the box (Figma: Button Vertical=True).
    var buttonsVertical: Bool = false
    /// Type=Dialog with a title: heading/m semibold, then the text in body/m 8 below, 24 around,
    /// and the buttons with 24 around. "**...**" in the text is a semibold part in the primary
    /// colour. Measured on the paywall's three notices, 2026-12-07.
    var title: String? = nil
    @ViewBuilder let content: () -> Content
    @ViewBuilder let buttons: () -> Buttons
    /// While a flow is played the dialog fades and grows in. A drawn frame shows it in place.
    @Environment(\.playEmit) private var playEmit
    @State private var arrived = false

    var body: some View {
        let simple = type == "Dialog-Simple" || title != nil
        let inPlace = playEmit == nil || arrived
        ZStack {
            DSScrim()
                .opacity(inPlace ? 1 : 0)
                .modifier(TapEmit(event: scrimEvent ?? "dismiss"))
            VStack(spacing: 0) {
                if simple {
                    let textStyle = title == nil ? TextStyles.bodyL : TextStyles.bodyM
                    VStack(alignment: .leading, spacing: Spacing.s8) {
                        if let title {
                            Text(title)
                                .tokenParagraph(TextStyles.headingM, weight: .semibold)
                                .foregroundStyle(SemColor.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if let text {
                            // A line break starts a new paragraph, 8 below the one before. "[[...]]"
                            // is a link, in the brand green (#91bf35). Measured on the "logged out"
                            // and "replace all data" dialogs, 2026-12-08.
                            ForEach(Array(text.components(separatedBy: "\n").enumerated()), id: \.offset) { _, paragraph in
                                richText(paragraph, style: textStyle, boldColor: SemColor.textPrimary, linkColor: Color(.sRGB, red: 145 / 255, green: 191 / 255, blue: 53 / 255, opacity: 1))
                                    .tokenParagraph(textStyle, weight: .regular)
                                    .foregroundStyle(SemColor.textSecondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .padding(.top, Spacing.s24)
                    .padding(.horizontal, Spacing.s24)
                } else {
                    VStack(alignment: .leading, spacing: Spacing.s20) { content() }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, Spacing.s20)
                        .padding(.horizontal, Spacing.s24)
                }
                DSButtonDock(vertical: buttonsVertical, insets: simple
                    ? EdgeInsets(top: 24, leading: 24, bottom: 24, trailing: 24)
                    : EdgeInsets(top: 20, leading: 24, bottom: 20, trailing: 24)) {
                    buttons()
                }
            }
            .background(SemColor.surfaceCont)
            .clipShape(RoundedRectangle(cornerRadius: Radius.r16))
            .padding(Spacing.s24)
            .scaleEffect(inPlace ? 1 : 0.94)
            .opacity(inPlace ? 1 : 0)
        }
        .onAppear {
            guard playEmit != nil else { return }
            withAnimation(.easeOut(duration: 0.2)) { arrived = true }
        }
    }
}

/// ds-sheet, Type=Modal, Height=Hug Content: a scrim over the whole screen and a white sheet at
/// the bottom, top corners 24, shadow/up/200. From the top: the handle (20 high), the header
/// when there is a title (56 high, heading/s semibold), the content, the button dock when there
/// are buttons, and 20 for the home indicator. Content padding as measured on two Family
/// details sheets, 2026-12-04: 20 at the sides; 8 above under a header, 20 without; 20 below
/// above a dock, 32 without. Not built: Full Screen and Fixed heights, the scrollbar, the
/// header's lead and trail.
struct DSModalSheet<Content: View, Buttons: View>: View {
    let title: String?
    var gap: CGFloat = Spacing.s12
    let hasButtons: Bool
    /// What a tap on the scrim emits while a flow is played; "dismiss" when the screen names none.
    var scrimEvent: String? = nil
    /// Height=Full Screen: the sheet's top sits 40 below the top of the screen and it reaches the
    /// bottom. Measured on the add-place form, 2026-12-07.
    var fullScreen: Bool = false
    /// The header's lead button (Ghost-Secondary, M, icon only) before the title; the title is
    /// then body/l semibold. Nil: no button.
    var leadIcon: String? = nil
    var leadEvent: String? = nil
    /// A line under the title (caption/l, tertiary); the header is then 70 high.
    var subtitle: String? = nil
    /// "titleSize": "M": the title in heading/m and the content directly under the header.
    /// Measured on the plan details and leave-family sheets, 2026-12-07.
    var largeTitle: Bool = false
    @ViewBuilder let content: () -> Content
    @ViewBuilder let buttons: () -> Buttons
    /// While a flow is played the sheet slides up and its scrim fades in. A drawn frame shows it in place.
    @Environment(\.playEmit) private var playEmit
    @State private var arrived = false

    var body: some View {
        let inPlace = playEmit == nil || arrived
        ZStack(alignment: .bottom) {
            DSScrim()
                .opacity(inPlace ? 1 : 0)
                .modifier(TapEmit(event: scrimEvent ?? "dismiss"))
            VStack(spacing: 0) {
                Capsule()
                    .fill(Color.black.opacity(0.1))
                    .frame(width: 52, height: 4)
                    .padding(.vertical, Spacing.s8)
                if let leadIcon {
                    HStack(spacing: -4) {
                        DSButton(type: "Ghost-Secondary", size: "M", label: nil, iconOnly: true, leadIcon: leadIcon, trailIcon: nil)
                            .modifier(TapEmit(event: leadEvent ?? "back"))
                        Text(title ?? "")
                            .tokenText(TextStyles.bodyL, weight: .semibold)
                            .foregroundStyle(SemColor.textPrimary)
                            .padding(.horizontal, Spacing.s8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, Spacing.s12)
                    .frame(height: 56)
                } else if let title {
                    // Not tokenText: that never shrinks, and a long title must be cut at the sheet's
                    // edge instead of making the sheet wider than the screen (seen 2026-12-07).
                    let titleStyle = largeTitle ? TextStyles.headingM : TextStyles.headingS
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.token(titleStyle.family, size: titleStyle.size).weight(.semibold))
                            .tracking(titleStyle.tracking)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .frame(height: titleStyle.lineHeight ?? 32)
                            .foregroundStyle(SemColor.textPrimary)
                        if let subtitle {
                            Text(subtitle)
                                .font(.token(TextStyles.captionL.family, size: TextStyles.captionL.size))
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .frame(height: TextStyles.captionL.lineHeight ?? 20)
                                .foregroundStyle(SemColor.textTertiary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.s20)
                    .frame(height: subtitle == nil ? 56 : 70)
                }
                VStack(alignment: .leading, spacing: gap) { content() }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.s20)
                    .padding(.top, largeTitle ? 0 : (title == nil || leadIcon != nil ? Spacing.s20 : Spacing.s8))
                    .padding(.bottom, hasButtons ? Spacing.s20 : 32)
                if hasButtons {
                    DSButtonDock { buttons() }
                }
                if fullScreen { Spacer(minLength: 0) }
                Color.clear.frame(height: 20)
            }
            .frame(maxHeight: fullScreen ? .infinity : nil, alignment: .top)
            .background(SemColor.surfaceCont)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: Radius.r24, topTrailingRadius: Radius.r24))
            .shadow(color: SemColor.effectShadow, radius: 3, x: 0, y: -4)
            .shadow(color: SemColor.effectShadow, radius: 1)
            .padding(.top, fullScreen ? 40 : 0)
            .offset(y: inPlace ? 0 : 900)
        }
        .onAppear {
            guard playEmit != nil else { return }
            withAnimation(.spring(response: 0.38, dampingFraction: 0.88)) { arrived = true }
        }
    }
}

/// ds-radio, Size=M: a 24 pt white circle with a 1.5 ring inside its edge, #070806 at 30% when
/// off; on, the ring and a 14 pt dot are #91bf35 (sem/accent/brand/base). Measured on the
/// paywall's price cards, 2026-12-07. Not built: the other sizes, disabled.
struct DSRadio: View {
    let selected: Bool

    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 24, height: 24)
            .overlay(
                Circle().strokeBorder(
                    selected ? SemColor.accentBrandBase : Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.3),
                    lineWidth: 1.5
                )
            )
            .overlay {
                if selected {
                    Circle().fill(SemColor.accentBrandBase).frame(width: 14, height: 14)
                }
            }
    }
}

/// ds-switch, Size=L: a 52 x 32 pill with a 24 white thumb, 4 from the edge. Off: #070806 at
/// 10% (sem/surface/alpha-bolder). On: sem/surface/brand. Thumb shadow shadow/down/100.
/// Measured on the Permissions screen, 2026-12-04. Not built: the other sizes, disabled.
struct DSSwitch: View {
    let on: Bool
    /// An instance override: the track's colour when on (Figma: #191a16 on the phone-activity screens).
    var fillOverride: Color? = nil
    /// What a change emits while a flow is played.
    var event: String? = nil
    /// While a flow is played a tap flips the switch; the screen file is not changed.
    @State private var flipped = false
    @Environment(\.playEmit) private var emit

    var body: some View {
        let on = self.on != flipped
        Circle()
            .fill(Color.white)
            .frame(width: 24, height: 24)
            .shadow(color: SemColor.effectShadow, radius: 2, x: 0, y: 2)
            .shadow(color: SemColor.effectShadow, radius: 1)
            .padding(4)
            .frame(width: 52, height: 32, alignment: on ? .trailing : .leading)
            .background(Capsule().fill(on ? (fillOverride ?? SemColor.surfaceBrand) : Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.1)))
            .contentShape(Capsule())
            .onTapGesture {
                guard let emit else { return }
                withAnimation(.easeOut(duration: 0.15)) { flipped.toggle() }
                if let event { emit(event) }
            }
            // The next state of a flow says where the switch stands; a flip made by the tap that
            // led there must not be counted on top of it (it showed "on" for a state that is off).
            .onChange(of: self.on) { flipped = false }
    }
}

/// ds-avatar-image, Image=Custom: a picture filling its box with a dark fade over it, clear at
/// the top to #070806 at 80% at the bottom, so text over the lower part stays readable.
/// Measured on Settings / Registered / Default, 2026-12-04. The other Image variants are not built.
struct DSAvatarImage: View {
    let image: String?
    let width: CGFloat
    let height: CGFloat
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        ZStack {
            #if canImport(UIKit)
            if let loaded = loadProductImage(image, in: productFolder) {
                Image(uiImage: loaded)
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()
            } else {
                SemColor.surfaceTertiary
            }
            #else
            SemColor.surfaceTertiary
            #endif
            LinearGradient(
                // The component's own fill in Figma, read 2026-12-08 from two instances (guest and
                // registered Settings): #070806 at 0 / 0.02 / 0.25 / 0.80 at 0 / 32.7% / 67.8% / 100%.
                // Before that it was measured off one photo as 15% -> 0.9, which drew too dark.
                stops: [
                    .init(color: Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0), location: 0),
                    .init(color: Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.02), location: 0.327),
                    .init(color: Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.25), location: 0.678),
                    .init(color: Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.8), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .frame(width: width, height: height)
    }
}

/// ds-tooltip, Type=Complex: a white box (radius 12, hairline stroke, shadow/down/400) with a
/// title (body/l semibold), a description (body/m, secondary colour), and a bottom row holding
/// the step dots on the left and buttons on the right. An arrow, 20 wide and 12.5 high, points
/// down from the middle of its bottom edge, or up from its top. 16 of clear space all round.
/// Measured on the map view's preview tip (25409:64276), 2026-12-04. Not built: Type=Simple,
/// arrows to the left and right, custom content.
struct DSTooltip<Buttons: View>: View {
    let title: String?
    let text: String?
    /// "down", "up" or "none".
    var arrow: String = "down"
    /// Up and down: how far the pointer sits from the middle, to the right when positive.
    /// Left: how far its middle sits below the box's top edge. Measured on the Migrate tour, 2026-12-07.
    var arrowOffset: CGFloat = 0
    /// Step dots (ds-indicator, Type=Dot): how many, and which one is current, counted from 1.
    var steps: Int = 0
    var step: Int = 1
    let hasButtons: Bool
    @ViewBuilder let buttons: () -> Buttons

    var body: some View {
        VStack(spacing: 0) {
            if arrow == "up" {
                TooltipArrow().rotation(.degrees(180)).fill(SemColor.surfaceContSecondary)
                    .frame(width: 20, height: 12.5)
                    .padding(.bottom, -0.5)
                    .padding(.top, 4)
                    .offset(x: arrowOffset)
            }
            VStack(alignment: .leading, spacing: Spacing.s12) {
                VStack(alignment: .leading, spacing: Spacing.s4) {
                    if let title {
                        Text(title)
                            .tokenParagraph(TextStyles.bodyL, weight: .semibold)
                            .foregroundStyle(SemColor.textPrimary)
                    }
                    if let text {
                        Text(text)
                            .tokenParagraph(TextStyles.bodyM, weight: .regular)
                            .foregroundStyle(SemColor.textSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if steps > 0 || hasButtons {
                    HStack(spacing: 0) {
                        HStack(spacing: 9) {
                            ForEach(0..<max(steps, 0), id: \.self) { index in
                                Circle()
                                    .fill(index == step - 1 ? Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 1) : SemColor.borderHandle)
                                    .frame(width: 6, height: 6)
                            }
                        }
                        Spacer(minLength: Spacing.s12)
                        HStack(spacing: Spacing.s12) { buttons() }
                    }
                    // The row is as high as its buttons (48 with L, 40 with M); the dots alone are 6.
                    .frame(minHeight: 6)
                }
            }
            .padding(Spacing.s16)
            .background(SemColor.surfaceContSecondary)
            .clipShape(RoundedRectangle(cornerRadius: Radius.r12))
            .overlay(RoundedRectangle(cornerRadius: Radius.r12).strokeBorder(SemColor.borderBase, lineWidth: 0.5))
            .overlay(alignment: .topLeading) {
                if arrow == "left" {
                    // The pointer on the box's left edge, its tip 12 outside.
                    TooltipArrow().rotation(.degrees(90)).fill(SemColor.surfaceContSecondary)
                        .frame(width: 20, height: 12.5)
                        .offset(x: -15.75, y: arrowOffset - 6.25)
                }
            }
            if arrow == "down" {
                TooltipArrow().fill(SemColor.surfaceContSecondary)
                    .frame(width: 20, height: 12.5)
                    .padding(.top, -0.5)
                    .padding(.bottom, 4)
                    .offset(x: arrowOffset)
            }
        }
        .shadow(color: SemColor.effectShadow, radius: 6, x: 0, y: 8)
        .shadow(color: SemColor.effectShadow, radius: 1)
        .padding(.top, arrow == "up" ? 0 : Spacing.s16)
        .padding(.bottom, arrow == "down" ? 0 : Spacing.s16)
        .padding(.horizontal, Spacing.s16)
    }
}

/// The tooltip's pointer: a triangle with its flat side on top and a slightly rounded tip below.
struct TooltipArrow: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let tip = CGPoint(x: rect.midX, y: rect.maxY)
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: tip.x + 2, y: tip.y - 2.5))
        path.addQuadCurve(to: CGPoint(x: tip.x - 2, y: tip.y - 2.5), control: tip)
        path.closeSubpath()
        return path
    }
}

/// ds-snackbar, Type=Default, text only: a dark bar, radius 8, 20 from the sides, with
/// shadow/down/400. Text in caption/l. Measured on Family details / Nickname updated,
/// 2026-12-04. Where it sits on the screen is set by the screen's top layer, not here. Not built: the lead
/// icon, the button and the other types.
struct DSSnackbar: View {
    let text: String
    /// A text button at the right (13 pt semibold in the brand text colour, in a 32 pt box 8 from
    /// the edge). Measured on Member location / Place added, 2026-12-07.
    var button: String? = nil
    var buttonEvent: String? = nil

    var body: some View {
        HStack(spacing: Spacing.s4) {
            Text(text)
                .tokenText(TextStyles.captionL, weight: .regular)
                .foregroundStyle(SemColor.textPrimaryInv)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, Spacing.s16)
            if let button {
                Text(button)
                    .font(.token(TextStyles.captionL.family, size: 13).weight(.semibold))
                    .foregroundStyle(SemColor.textBrand)
                    .padding(.horizontal, Spacing.s16)
                    .frame(height: 32)
                    .padding(.trailing, Spacing.s8)
                    .modifier(TapEmit(event: buttonEvent))
            } else {
                Color.clear.frame(width: Spacing.s12, height: 1)
            }
        }
            // 48 high either way: 14 around the text, or 8 around the 32 pt button.
            .padding(.vertical, button == nil ? 14 : 8)
            .background(Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 1))
            .clipShape(RoundedRectangle(cornerRadius: Radius.r8))
            .overlay(RoundedRectangle(cornerRadius: Radius.r8).strokeBorder(SemColor.borderBase, lineWidth: 0.5))
            .shadow(color: SemColor.effectShadow, radius: 6, x: 0, y: 8)
            .shadow(color: SemColor.effectShadow, radius: 1)
            .padding(.vertical, Spacing.s12)
            .padding(.horizontal, Spacing.s20)
    }
}

/// ds-input-verify: one cell per character of a code.
/// Library look ("box"): cells 54 high on a faint fill with radius 8, 8 apart; a critical
/// stroke when invalid. KinSense look ("underline", a product override): no fill, a 1.5 line
/// under each cell, 12 apart; the line of the cell being typed is in the brand colour.
/// Characters in heading/m bold. The hint sits 12 below in caption/s.
/// Measured on the Join family frames and the component set, 2026-12-04. Not built: hidden
/// characters and the validating state; the library look of a focused cell was not read.
struct DSInputVerify: View {
    let value: String
    var length: Int = 6
    /// "Empty", "Typing-Show", "Filled-Show" or "Invalid".
    var state: String = "Empty"
    var focus: Bool = false
    var hint: String? = nil
    /// What is emitted, while a flow is played, when the last cell is filled.
    var completeEvent: String? = nil
    var nodeOverrides: [String: JSONValue] = [:]
    @Environment(\.componentOverrides) private var overrides
    /// While a flow is played the code can be typed: an unseen text field takes the keys and the
    /// cells show them. What is typed lives only in the play.
    @Environment(\.playEmit) private var playEmit
    @State private var typed: String? = nil
    @FocusState private var typing: Bool

    var body: some View {
        let underline = overrides.value("InputVerify", "cell", node: nodeOverrides)?.stringValue == "underline"
        let invalid = state == "Invalid"
        let characters = Array((typed ?? value).prefix(length)).map(String.init)
        let focus = playEmit != nil ? typing : self.focus
        VStack(spacing: Spacing.s12) {
            HStack(spacing: underline ? Spacing.s12 : Spacing.s8) {
                ForEach(0..<max(length, 1), id: \.self) { index in
                    let focused = focus && !invalid && index == characters.count
                    Text(index < characters.count ? characters[index] : "")
                        .tokenText(TextStyles.headingM, weight: .bold)
                        .foregroundStyle(overrides.color("InputVerify", "valueColor", node: nodeOverrides) ?? SemColor.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(underline ? Color.clear : Color.black.opacity(0.03))
                        .clipShape(RoundedRectangle(cornerRadius: underline ? 0 : Radius.r8))
                        .overlay {
                            if !underline && invalid {
                                RoundedRectangle(cornerRadius: Radius.r8).strokeBorder(SemColor.borderCritical, lineWidth: 1)
                            } else if !underline && focused {
                                // Figma (KinShield verify email): the cell waiting for a digit has a 1.5
                                // sem.border.active edge.
                                RoundedRectangle(cornerRadius: Radius.r8).strokeBorder(TokenStore.color("sem.border.active") ?? SemColor.borderBrand, lineWidth: 1.5)
                            }
                        }
                        .overlay(alignment: .bottom) {
                            if underline {
                                // Figma: a 1.5 stroke on the bottom side only, centred on the edge.
                                Rectangle()
                                    .fill(invalid ? SemColor.borderCriticalAlt : (focused ? SemColor.borderBrand : SemColor.borderBolder))
                                    .frame(height: 1.5)
                                    .offset(y: 0.75)
                            }
                        }
                }
            }
            if let hint {
                // Wraps, centred: a long hint (KinShield's "wrong code 3 times") had widened the field.
                Text(hint)
                    .tokenParagraph(TextStyles.captionS, weight: .regular)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(invalid ? SemColor.textCritical : SemColor.textTertiary)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity)
        .background {
            if playEmit != nil {
                TextField("", text: Binding(
                    get: { typed ?? value },
                    set: { typed = String($0.uppercased().prefix(length)) }))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($typing)
                    .opacity(0.01)
                    .onChange(of: typed) {
                        if let typed, typed.count == length, let completeEvent { playEmit?(completeEvent) }
                    }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { if playEmit != nil { typing = true } }
        .onAppear { if playEmit != nil && self.focus { typing = true } }
    }
}

/// ds-card, Style=Shadow. Library: radius 12 (unit/card/border-radius/m), 16 padding, no stroke.
/// Screens change the radius and the shadow on single cards; both come in as overrides.
struct DSCard<Content: View>: View {
    /// "Shadow" (white, shadow/center/200) or "Alpha" (a faint fill, no shadow).
    var style: String = "Shadow"
    /// Space between the children (Figma: the gap of the card's content slot).
    var gap: CGFloat = Spacing.s16
    var nodeOverrides: [String: JSONValue] = [:]
    @ViewBuilder let content: () -> Content
    @Environment(\.componentOverrides) private var overrides
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        let radius = overrides.length("Card", "radius", node: nodeOverrides) ?? Radius.r12
        // Per instance: the padding (16 in the library), the stroke's width (1), and a picture
        // drawn over the fill, stretched to the card (the pattern of the paywall's plan cards).
        let padding = overrides.length("Card", "padding", node: nodeOverrides) ?? Spacing.s16
        let strokeWidth: CGFloat = { if case .number(let n)? = overrides.value("Card", "strokeWidth", node: nodeOverrides) { return CGFloat(n) }; return 1 }()
        let picture = overrides.value("Card", "image", node: nodeOverrides)?.stringValue
        let alpha = style == "Alpha"
        // Border: no fill, no shadow, a 1 pt border inside the edge (measured on Feedback).
        let border = style == "Border"
        let shadow = overrides.value("Card", "shadow", node: nodeOverrides)?.stringValue ?? (alpha || border ? "none" : "center-200")
        let fill = overrides.color("Card", "fill", node: nodeOverrides) ?? (border ? Color.clear : (alpha ? SemColor.surfaceAlpha : SemColor.surfaceBaseAlt))
        let stroke = overrides.color("Card", "stroke", node: nodeOverrides) ?? (border ? SemColor.borderBase : nil)
        let align = overrides.value("Card", "strokeAlign", node: nodeOverrides)?.stringValue ?? "inside"
        // How far the 1 pt stroke sits outside the card's edge: inside 0, centre 0.5, outside 1.
        let out: CGFloat = align == "outside" ? strokeWidth : (align == "center" ? strokeWidth / 2 : 0)
        VStack(alignment: .leading, spacing: gap) {
            content()
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack {
                fill
                #if canImport(UIKit)
                if let loaded = loadProductImage(picture, in: productFolder) {
                    Image(uiImage: loaded).resizable()
                }
                #endif
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: radius))
        .overlay(
            // The library card has no stroke; screens add one, inside, on or outside the edge.
            // "strokeStyle": "dashed" is Figma's 4 on, 4 off (the suggested addresses on the Places list).
            RoundedRectangle(cornerRadius: radius + out)
                .strokeBorder(stroke ?? Color.clear, style: StrokeStyle(
                    lineWidth: stroke == nil ? 0 : strokeWidth,
                    dash: overrides.value("Card", "strokeStyle", node: nodeOverrides)?.stringValue == "dashed" ? [4, 4] : []
                ))
                .padding(-out)
        )
        .modifier(CardShadow(name: shadow))
    }
}

/// Figma's shadow/center styles: 200 is blur 8 and 4, 400 is blur 16 and 8, both at 5%.
struct CardShadow: ViewModifier {
    let name: String

    func body(content: Content) -> some View {
        if name == "center-400" {
            content.modifier(CenterShadow300())
        } else if name == "none" {
            content
        } else {
            content.modifier(CenterShadow200())
        }
    }
}

/// ds-list-item, Type=Default, Padding=False. Library: main text body/m regular, sub text caption/m in
/// the tertiary text colour, no padding. Screens restyle the texts and add padding on single
/// rows; those come in as overrides. The divider sits 12 below the row, as in Figma, so a list
/// with a 12 gap shows it at the top edge of the next row.
struct DSListItem<Lead: View, Trail: View>: View {
    let title: String
    let subtitle: String?
    var divider: Bool = false
    var type: String = "Default"
    var checked: Bool = false
    var nodeOverrides: [String: JSONValue] = [:]
    @ViewBuilder let lead: () -> Lead
    @ViewBuilder let trail: () -> Trail
    @Environment(\.componentOverrides) private var overrides

    var body: some View {
        let subtitleStyle = resolveTextStyle(overrides.value("ListItem", "subtitleStyle", node: nodeOverrides)) ?? TextStyles.captionM
        let titleStyle = resolveTextStyle(overrides.value("ListItem", "titleStyle", node: nodeOverrides)) ?? TextStyles.bodyM
        let titleWeight = overrides.value("ListItem", "titleWeight", node: nodeOverrides).map { resolveWeight($0) } ?? .regular
        HStack(spacing: 0) {
            if type == "Setting: Single-Select" {
                // One choice in a list: the lead place (24, kept when empty) and the title are
                // centred together in the row; the check sits at the far right and only shows
                // on the chosen row, so every row keeps the same layout.
                HStack(spacing: 0) {
                    // Color.clear holds the 24 pt place when the lead slot is empty.
                    Color.clear
                        .frame(width: 24, height: 24)
                        .overlay { lead() }
                        .opacity(Double(overrides.length("ListItem", "leadOpacity", node: nodeOverrides) ?? 1))
                    Text(title)
                        .tokenParagraph(titleStyle, weight: titleWeight)
                        .foregroundStyle(overrides.color("ListItem", "titleColor", node: nodeOverrides) ?? SemColor.textPrimary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                IconView(name: "ic-line-check", size: 24)
                    .foregroundStyle(SemColor.iconBrand)
                    .opacity(checked ? 1 : 0)
            } else {
            HStack(spacing: Spacing.s16) {
                lead()
                VStack(alignment: .leading, spacing: Spacing.s2) {
                    // The title takes the width left over and wraps onto more lines when it must.
                    Text(title)
                        .tokenParagraph(titleStyle, weight: titleWeight)
                        .foregroundStyle(overrides.color("ListItem", "titleColor", node: nodeOverrides) ?? SemColor.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let subtitle {
                        Text(subtitle)
                            .tokenParagraph(subtitleStyle, weight: .regular)
                            .foregroundStyle(overrides.color("ListItem", "subtitleColor", node: nodeOverrides) ?? SemColor.textTertiary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            // A product may keep the library's 16 between the text and the trail ("trailGap") and
            // its 8 between trail items ("trailSpacing"); KinShield does. Without them: 0 and 16.
            if let gap = overrides.length("ListItem", "trailGap", node: nodeOverrides), gap > 0 {
                Color.clear.frame(width: gap, height: 1)
            }
            HStack(spacing: overrides.length("ListItem", "trailSpacing", node: nodeOverrides) ?? Spacing.s16) {
                trail()
            }
            }
        }
        .padding(.top, overrides.length("ListItem", "paddingTop", node: nodeOverrides) ?? 0)
        .padding(.bottom, overrides.length("ListItem", "paddingBottom", node: nodeOverrides) ?? 0)
        .overlay(alignment: .bottom) {
            if divider {
                Rectangle()
                    .fill(SemColor.borderBase)
                    .frame(height: 1)
                    .offset(y: Spacing.s12)
            }
        }
    }
}

struct DSSheet<Header: View, Content: View>: View {
    var nodeOverrides: [String: JSONValue] = [:]
    /// A pulled-up sheet: the handle and the "header" slot stay in place (96 high with a row of
    /// 48 pt buttons: handle 20, 8, the row, 20 below; 20 at the sides) and the content under it
    /// is moved up by scrollY and cut off at the header. Measured on Places / Three places, 2026-12-04.
    var hasHeader: Bool = false
    var scrollY: CGFloat = 0
    @ViewBuilder let header: () -> Header
    @ViewBuilder let content: () -> Content
    @Environment(\.componentOverrides) private var overrides
    @Environment(\.sheetMinHeight) private var minHeight
    @Environment(\.playEmit) private var playEmit

    /// The content of a pulled-up sheet, as it is laid out under the header.
    private var scrolledContent: some View {
        VStack(alignment: .leading, spacing: Spacing.s12) {
            content()
        }
        .padding(.horizontal, Spacing.s16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        // Library: radius 24 (component.sheet-bottom), no gradient.
        let radius = overrides.length("Sheet", "radius", node: nodeOverrides) ?? Radius.r24
        let gradientTop = overrides.color("Sheet", "gradientTop", node: nodeOverrides) ?? Color.clear
        if hasHeader {
            VStack(spacing: 0) {
                VStack(spacing: Spacing.s8) {
                    Capsule()
                        .fill(Color.black.opacity(0.1))
                        .frame(width: 52, height: 4)
                        .padding(.vertical, Spacing.s8)
                    header()
                }
                .padding(.horizontal, Spacing.s20)
                .padding(.bottom, Spacing.s20)
                .frame(maxWidth: .infinity)
                .background(overrides.color("Sheet", "headerFill", node: nodeOverrides) ?? SemColor.surfaceBaseAlt)
                .zIndex(1)
                if playEmit != nil {
                    // While a flow is played the content scrolls by touch. It starts at scrollY, and
                    // moves there again when the next state of the same screen has another scrollY.
                    ScrollViewReader { proxy in
                        ScrollView(.vertical, showsIndicators: false) {
                            scrolledContent
                                .padding(.bottom, Spacing.s40)
                                .overlay(alignment: .top) {
                                    VStack(spacing: 0) {
                                        Color.clear.frame(height: max(0, scrollY))
                                        Color.clear.frame(height: 1).id("sheet-start")
                                    }
                                    .allowsHitTesting(false)
                                }
                        }
                        .onAppear { proxy.scrollTo("sheet-start", anchor: .top) }
                        .onChange(of: scrollY) {
                            withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo("sheet-start", anchor: .top) }
                        }
                    }
                } else {
                    Color.clear
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .overlay(alignment: .top) {
                            scrolledContent
                                .fixedSize(horizontal: false, vertical: true)
                                .offset(y: -scrollY)
                        }
                        .clipped()
                }
            }
            .frame(height: minHeight, alignment: .top)
            .background(
                ZStack {
                    SemColor.surfaceBaseAlt
                    LinearGradient(colors: [gradientTop, gradientTop.opacity(0)], startPoint: .top, endPoint: .bottom)
                }
            )
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: radius, topTrailingRadius: radius))
        } else {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.black.opacity(0.1))
                .frame(width: 52, height: 4)
                .padding(.vertical, Spacing.s8)
            VStack(alignment: .leading, spacing: Spacing.s12) {
                content()
            }
            .padding(.horizontal, Spacing.s16)
            .padding(.vertical, Spacing.s20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: minHeight, alignment: .top)
        .background(
            ZStack {
                SemColor.surfaceBaseAlt
                LinearGradient(
                    colors: [gradientTop, gradientTop.opacity(0)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        )
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: radius, topTrailingRadius: radius))
        .shadow(color: SemColor.effectShadow, radius: 6, x: 0, y: -8)
        .shadow(color: SemColor.effectShadow, radius: 1)
        }
    }
}

/// ds-chip, Icon Chip=False, Size=M, State=Enabled, Square=True: 40 high, 8 and 12 padding, white
/// fill, a 0.5 pt border of #070806 at 30% on the edge, radius 8, label 14/20 medium.
/// Measured on the Feedback screen, 2026-12-04. Not built: other sizes, states, icons, the pill shape.
struct DSChip: View {
    let label: String
    /// State=Selected: a pale green fill (#effbcd) and a green hairline (#b4e544). Measured on
    /// the Delete account screen, 2026-12-08.
    var selected: Bool = false

    var body: some View {
        Text(label)
            .tokenText(TextStyles.captionL, weight: .medium)
            .foregroundStyle(SemColor.textPrimary)
            .lineLimit(1)
            .padding(.horizontal, Spacing.s12)
            .frame(height: 40)
            .background(selected ? Color(.sRGB, red: 239 / 255, green: 251 / 255, blue: 205 / 255, opacity: 1) : SemColor.surfaceBaseAlt)
            .clipShape(RoundedRectangle(cornerRadius: Radius.r8))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.r8)
                    .stroke(selected ? Color(.sRGB, red: 180 / 255, green: 229 / 255, blue: 68 / 255, opacity: 1) : Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.3), lineWidth: 0.5)
            )
    }
}

/// ds-input-textarea, Size=L, State=Enabled: a field with a faint fill (#070806 at 3%), radius 8,
/// 16 at the sides, text 15/22 starting 13 from the top, at least 72 high. The placeholder is in
/// the tertiary colour. Measured on the Feedback screen, 2026-12-04. Not built: label, hint,
/// counter, focus, other states and sizes, long text that scrolls inside the field.
struct DSInputTextarea: View {
    let value: String?
    let placeholder: String?

    var body: some View {
        let empty = (value ?? "").isEmpty
        Text(empty ? (placeholder ?? "") : (value ?? ""))
            .tokenParagraph(TextStyles.bodyS, weight: .regular)
            .foregroundStyle(empty ? SemColor.textTertiary : SemColor.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.s16)
            .padding(.vertical, 13)
            .frame(minHeight: 72, alignment: .top)
            .background(SemColor.surfaceAlpha)
            .clipShape(RoundedRectangle(cornerRadius: Radius.r8))
    }
}

/// A row that continues on the next line when a child does not fit. The same gap is used between
/// children and between lines. Used by a horizontal Stack with "wrap": true.
struct FlowLayout: Layout {
    var spacing: CGFloat

    private func arrange(width: CGFloat, subviews: Subviews) -> (size: CGSize, origins: [CGPoint]) {
        var origins: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0
        var widest: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width + 0.01 {
                x = 0
                y += lineHeight + spacing
                lineHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            x += size.width
            widest = max(widest, x)
            x += spacing
            lineHeight = max(lineHeight, size.height)
        }
        return (CGSize(width: widest, height: y + lineHeight), origins)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let given = proposal.width.flatMap { $0.isFinite ? $0 : nil }
        let result = arrange(width: given ?? .greatestFiniteMagnitude, subviews: subviews)
        return CGSize(width: given ?? result.size.width, height: result.size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(width: bounds.width, subviews: subviews)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.origins[index].x, y: bounds.minY + result.origins[index].y), proposal: .unspecified)
        }
    }
}

/// ds-search-bar, Size=L: 50 high, a 24 search icon, 12, the value in body/l, and a 1 pt line
/// under the whole field: the active border colour (#91bf35) with a caret when focused,
/// #070806 at 15% when not. A value that is focused is followed by a round clear button. The
/// placeholder is in the quaternary text colour. Measured on the address search, 2026-12-04.
/// Not built: the other sizes, a cancel button, lead and trail outside the field.
struct DSSearchBar: View {
    let value: String
    let placeholder: String?
    var focus: Bool = false
    var clearEvent: String? = nil
    /// What the keyboard's return key emits while a flow is played.
    var submitEvent: String? = nil
    /// While a flow is played the field is real: it can be typed into.
    @Environment(\.playEmit) private var playEmit
    @State private var typed: String? = nil
    @FocusState private var typing: Bool

    var body: some View {
        let shown = typed ?? value
        HStack(spacing: Spacing.s12) {
            IconView(name: "ic-line-search", size: 24)
                .foregroundStyle(SemColor.iconPrimary)
            Group {
                if playEmit != nil {
                    TextField("", text: Binding(get: { typed ?? value }, set: { typed = $0 }), prompt: Text(placeholder ?? "").foregroundStyle(SemColor.textQuaternary))
                        .font(.token(TextStyles.bodyL.family, size: TextStyles.bodyL.size))
                        .autocorrectionDisabled()
                        .tint(SemColor.borderActive)
                        .focused($typing)
                        .foregroundStyle(SemColor.textPrimary)
                        .submitLabel(.search)
                        .onSubmit { if let submitEvent, let playEmit { playEmit(submitEvent) } }
                } else {
                    // Not tokenText: that never shrinks, and a long search text must be cut at the field's edge.
                    Text(value.isEmpty ? (placeholder ?? "") : value)
                        .font(.token(TextStyles.bodyL.family, size: TextStyles.bodyL.size))
                        .tracking(TextStyles.bodyL.tracking)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(height: TextStyles.bodyL.lineHeight ?? 26)
                        .foregroundStyle(value.isEmpty ? SemColor.textQuaternary : SemColor.textPrimary)
                        .overlay(alignment: value.isEmpty ? .leading : .trailing) {
                            if focus {
                                Rectangle().fill(SemColor.borderActive).frame(width: 1, height: 22).offset(x: value.isEmpty ? -0.5 : 0.5)
                            }
                        }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if focus && !shown.isEmpty {
                IconView(name: "ic-line-x-mark", size: 16)
                    .foregroundStyle(SemColor.iconPrimary)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(SemColor.surfaceAlpha))
                    .contentShape(Circle())
                    .onTapGesture {
                        guard let playEmit else { return }
                        typed = ""
                        if let clearEvent { playEmit(clearEvent) }
                    }
            }
        }
        .frame(height: 50)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(focus || typing ? SemColor.borderActive : Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.15))
                .frame(height: 1)
        }
        .onAppear { if playEmit != nil && focus { typing = true } }
    }
}

/// ds-input-inline, Size=L, with a label: the label (caption/l, secondary) with an optional red
/// asterisk, then a 48 pt field with the value at the left in body/l, a 1 pt line under it
/// (#070806 at 15%; the active colour with a caret when focused) and an optional clear button.
/// Disabled fades the field to 0.3. Measured on the add-place form, 2026-12-07.
struct DSInputLabeled: View {
    let label: String
    let value: String
    var placeholder: String? = nil
    var required: Bool = false
    var focus: Bool = false
    var clear: Bool = false
    var disabled: Bool = false
    var clearEvent: String? = nil
    var nodeOverrides: [String: JSONValue] = [:]
    @Environment(\.componentOverrides) private var overrides
    /// While a flow is played an enabled field is real: it can be typed into.
    @Environment(\.playEmit) private var playEmit
    @State private var typed: String? = nil
    @FocusState private var typing: Bool

    var body: some View {
        let weight = overrides.value("InputInline", "valueWeight", node: nodeOverrides).map { resolveWeight($0) } ?? .regular
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Text(label)
                    .tokenText(TextStyles.captionL, weight: .regular)
                    .foregroundStyle(SemColor.textSecondary)
                if required {
                    Text("*")
                        .font(.token(TextStyles.captionL.family, size: 13).weight(.medium))
                        .foregroundStyle(SemColor.textCritical)
                }
            }
            .frame(height: 20)
            HStack(spacing: Spacing.s8) {
                Group {
                    if playEmit != nil && !disabled {
                        TextField("", text: Binding(get: { typed ?? value }, set: { typed = $0 }), prompt: Text(placeholder ?? "").foregroundStyle(SemColor.textQuaternary))
                            .font(.token(TextStyles.bodyL.family, size: TextStyles.bodyL.size).weight(weight))
                            .autocorrectionDisabled()
                            .tint(SemColor.borderActive)
                            .focused($typing)
                            .foregroundStyle(SemColor.textPrimary)
                    } else {
                        // Not tokenText: that never shrinks, and a long address must be cut at the field's edge.
                        Text(value.isEmpty ? (placeholder ?? "") : value)
                            .font(.token(TextStyles.bodyL.family, size: TextStyles.bodyL.size).weight(value.isEmpty ? .regular : weight))
                            .tracking(TextStyles.bodyL.tracking)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .frame(height: TextStyles.bodyL.lineHeight ?? 26)
                            .foregroundStyle(value.isEmpty ? SemColor.textQuaternary : SemColor.textPrimary)
                            .overlay(alignment: value.isEmpty ? .leading : .trailing) {
                                if focus {
                                    Rectangle().fill(SemColor.borderActive).frame(width: 1, height: 22).offset(x: value.isEmpty ? -0.5 : 0.5)
                                }
                            }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if clear {
                    IconView(name: "ic-line-x-mark", size: 16)
                        .foregroundStyle(SemColor.iconPrimary)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(SemColor.surfaceAlpha))
                        .contentShape(Circle())
                        .onTapGesture {
                            guard let playEmit else { return }
                            typed = ""
                            if let clearEvent { playEmit(clearEvent) }
                        }
                }
            }
            .frame(height: 48)
            .opacity(disabled ? 0.3 : 1)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill((focus || typing) && !disabled ? SemColor.borderActive : Color(.sRGB, red: 7 / 255, green: 8 / 255, blue: 6 / 255, opacity: 0.15))
                    .frame(height: 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear { if playEmit != nil && focus && !disabled { typing = true } }
    }
}
