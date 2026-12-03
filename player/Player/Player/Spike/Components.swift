// First pass at the real design system components used by the KinSense map sheet.
// Measurements come from the Figma frame (node 27673:113438), read on 2026-12-02.
// Where the KinSense screen differs from the library component, the value is in
// KinSenseOverride below; these will move into KinSense's override file.
// Icons are drawn from the product's icon packs (see IconPack.swift).

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Values where KinSense's instances differ from the library components.
enum KinSenseOverride {
    static let buttonRadiusIconOnly: CGFloat = 12       // library: full pill
    static let buttonRadiusText: CGFloat = 16           // library: full pill
    static let sheetRadius: CGFloat = 32
    static let sheetGradientTop = Color(.sRGB, red: 0xF7 / 255, green: 0xFE / 255, blue: 0xE7 / 255, opacity: 1)
    static let listItemTitle = BrandColor.brand950      // library: sem.text.primary
    static let avatarFill = Color(.sRGB, red: 0xC7 / 255, green: 0xDC / 255, blue: 0xFD / 255, opacity: 1)
    static let inputValue = BrandColor.brand950         // literal #192D0C in Figma, no variable
    static let inputUnderline = BrandColor.brand400     // literal #B4E544 in Figma, no variable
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
    /// Name of a picture in the product's "images" folder, without the file ending.
    var image: String? = nil
    @Environment(\.productFolder) private var productFolder

    var body: some View {
        Circle()
            .fill(KinSenseOverride.avatarFill)
            .frame(width: size, height: size)
            .overlay(
                Text(initials)
                    .font(.custom("Brygada 1918", fixedSize: size / 2).weight(.bold))
                    .foregroundStyle(KinSenseOverride.avatarText)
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
func loadProductImage(_ name: String?, in productFolder: URL?) -> UIImage? {
    guard let name, !name.isEmpty, let productFolder else { return nil }
    let base = productFolder.appendingPathComponent("images").appendingPathComponent(name)
    for ending in ["jpeg", "jpg", "png"] {
        if let image = UIImage(contentsOfFile: base.appendingPathExtension(ending).path) { return image }
    }
    return nil
}
#endif

/// ds-input-inline, Size L, as used for the invite code: the value with a line under it and
/// an icon after it, centred. Measurements from the Figma frame, read 2026-12-02.
struct DSInputInline: View {
    let value: String
    let trailIcon: String?

    var body: some View {
        HStack(spacing: Spacing.s12) {
            Text(value)
                .tokenText(TextStyles.subheadingM, weight: .bold)
                .foregroundStyle(KinSenseOverride.inputValue)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(KinSenseOverride.inputUnderline)
                        .frame(height: 1)
                        .offset(y: 0.5)
                }
            if let trailIcon {
                IconView(name: trailIcon, size: 20)
                    .foregroundStyle(SemColor.iconPrimary)
            }
        }
        .padding(.horizontal, Spacing.s16)
        .frame(height: 48)
        .frame(maxWidth: .infinity)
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
