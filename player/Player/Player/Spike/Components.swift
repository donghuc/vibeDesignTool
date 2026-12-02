// First pass at the real design system components used by the KinSense map sheet.
// Measurements come from the Figma frame (node 27673:113438), read on 2026-12-02.
// Where the KinSense screen differs from the library component, the value is in
// KinSenseOverride below; these will move into KinSense's override file.
// Icons are SF Symbols stand-ins until the icon pack exists (task F-7).

import SwiftUI

/// Values where KinSense's instances differ from the library components.
enum KinSenseOverride {
    static let buttonRadiusIconOnly: CGFloat = 12       // library: full pill
    static let buttonRadiusText: CGFloat = 16           // library: full pill
    static let sheetRadius: CGFloat = 32
    static let sheetGradientTop = Color(.sRGB, red: 0xF7 / 255, green: 0xFE / 255, blue: 0xE7 / 255, opacity: 1)
    static let listItemTitle = BrandColor.brand950      // library: sem.text.primary
    static let avatarFill = Color(.sRGB, red: 0xC7 / 255, green: 0xDC / 255, blue: 0xFD / 255, opacity: 1)
    static let avatarText = Color(.sRGB, red: 0x3B / 255, green: 0x82 / 255, blue: 0xF6 / 255, opacity: 1)
}

/// Two soft shadows with no offset: the token "shadow/center/200".
struct CenterShadow200: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: SemColor.effectShadow, radius: 4)
            .shadow(color: SemColor.effectShadow, radius: 2)
    }
}

struct IconView: View {
    let name: String
    let size: CGFloat

    private static let standIns: [String: String] = [
        "icon/24/saved-place": "mappin.and.ellipse",
        "icon/24/family": "person.3",
        "icon/24/pro": "crown",
        "ic-line-x-mark": "xmark",
        "weather/fog-cloud": "cloud.fog",
    ]

    var body: some View {
        if let symbol = IconView.standIns[name] {
            Image(systemName: symbol)
                .font(.system(size: size * 0.72, weight: .regular))
                .frame(width: size, height: size)
        } else {
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color.red, style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                .frame(width: size, height: size)
        }
    }
}

struct DSText: View {
    let text: String
    let style: TokenTextStyle
    let weight: Font.Weight

    var body: some View {
        Text(text)
            .tokenText(style, weight: weight)
            .foregroundStyle(SemColor.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DSButton: View {
    let type: String
    let size: String
    let label: String?
    let iconOnly: Bool
    let leadIcon: String?
    let trailIcon: String?

    private var height: CGFloat {
        switch size {
        case "XS": return 24
        case "S": return 32
        case "L": return 48
        case "XL": return 56
        default: return 40
        }
    }
    private var iconSize: CGFloat { size == "XS" ? 20 : 24 }
    private var isWhite: Bool { type.hasPrefix("White") }
    private var isGhost: Bool { type.hasPrefix("Ghost") }
    private var isOutline: Bool { type.hasPrefix("Outline") }
    private var fill: Color {
        if isWhite { return SemColor.surfaceBaseAlt }
        if isGhost || isOutline { return Color.clear }
        return SemColor.accentBrandBase
    }
    private var content: Color { SemColor.textPrimary }
    private var radius: CGFloat {
        if size == "XS" { return height / 2 }
        return iconOnly ? KinSenseOverride.buttonRadiusIconOnly : KinSenseOverride.buttonRadiusText
    }

    var body: some View {
        HStack(spacing: 0) {
            if let leadIcon {
                IconView(name: leadIcon, size: iconSize)
            }
            if !iconOnly, let label {
                Text(label)
                    .tokenText(TextStyles.actionL, weight: .semibold)
                    .padding(.horizontal, Spacing.s8)
            }
            if let trailIcon {
                IconView(name: trailIcon, size: iconSize)
            }
        }
        .foregroundStyle(content)
        .padding(.horizontal, iconOnly ? 0 : Spacing.s16)
        .frame(width: iconOnly ? height : nil, height: height)
        .background(fill)
        .clipShape(RoundedRectangle(cornerRadius: radius))
        .overlay(
            RoundedRectangle(cornerRadius: radius)
                .stroke(SemColor.borderBase, lineWidth: isWhite || isOutline ? 1 : 0)
        )
        .modifier(ShadowIf(active: isWhite))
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

    var body: some View {
        Text(label)
            .tokenText(TextStyles.captionL, weight: .medium)
            .foregroundStyle(BrandColor.brand950)
            .padding(.horizontal, Spacing.s8)
            .background(SemColor.accentBrandSubtle)
            .clipShape(RoundedRectangle(cornerRadius: Radius.r4))
    }
}

struct DSAvatar: View {
    let size: CGFloat
    let initials: String

    var body: some View {
        Circle()
            .fill(KinSenseOverride.avatarFill)
            .frame(width: size, height: size)
            .overlay(
                Text(initials)
                    .font(.custom("Brygada 1918", fixedSize: size / 2).weight(.bold))
                    .foregroundStyle(KinSenseOverride.avatarText)
            )
            .overlay(Circle().stroke(SemColor.borderSubtle, lineWidth: 0.5))
    }
}

struct DSCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s16) {
            content()
        }
        .padding(Spacing.s16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SemColor.surfaceBaseAlt)
        .clipShape(RoundedRectangle(cornerRadius: Radius.r16))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.r16)
                .stroke(SemColor.borderBase, lineWidth: 1)
        )
        .modifier(CenterShadow200())
    }
}

struct DSListItem<Lead: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder let lead: () -> Lead

    var body: some View {
        HStack(spacing: Spacing.s16) {
            lead()
            VStack(alignment: .leading, spacing: Spacing.s2) {
                Text(title)
                    .tokenText(TextStyles.bodyL, weight: .semibold)
                    .foregroundStyle(KinSenseOverride.listItemTitle)
                if let subtitle {
                    Text(subtitle)
                        .tokenText(TextStyles.bodyM, weight: .regular)
                        .foregroundStyle(SemColor.textSecondary)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 56)
    }
}

struct DSSheet<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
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
        .background(
            ZStack {
                SemColor.surfaceBaseAlt
                LinearGradient(
                    colors: [KinSenseOverride.sheetGradientTop, KinSenseOverride.sheetGradientTop.opacity(0)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        )
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: KinSenseOverride.sheetRadius, topTrailingRadius: KinSenseOverride.sheetRadius))
        .shadow(color: SemColor.effectShadow, radius: 6, x: 0, y: -8)
        .shadow(color: SemColor.effectShadow, radius: 1)
    }
}
