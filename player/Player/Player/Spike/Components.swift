// Spike S1: three rough components for part of the KinSense map screen.
// Values are read from the generated tokens where the tokens define them.
// Icons are SF Symbols placeholders; the real icon set arrives in task F-7.

import SwiftUI

struct SectionHeading: View {
    let text: String

    var body: some View {
        Text(text)
            .tokenText(TextStyles.headingM, weight: .semibold)
            .foregroundStyle(SemColor.textPrimary)
    }
}

struct Badge: View {
    let label: String
    let tone: String

    var body: some View {
        Text(label)
            .tokenText(TextStyles.captionL, weight: .medium)
            .foregroundStyle(BrandColor.brand950)
            .padding(.horizontal, Spacing.s8)
            .padding(.vertical, Spacing.s2)
            .background(SemColor.accentBrandSubtle)
            .clipShape(RoundedRectangle(cornerRadius: Radius.r4))
    }
}

struct Avatar: View {
    let name: String
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(BrandColor.info150)
            .frame(width: size, height: size)
            .overlay(
                Text(String(name.prefix(1)))
                    .font(.custom("Brygada 1918", fixedSize: size / 2).weight(.bold))
                    .foregroundStyle(BrandColor.info500)
            )
            .overlay(Circle().stroke(SemColor.borderSubtle, lineWidth: 0.5))
    }
}

struct MemberCard: View {
    let name: String
    let status: String?
    let badge: String?
    let weather: String?

    private var showsStatusRow: Bool {
        (badge != nil && badge != "none") || weather != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s12) {
            if showsStatusRow {
                HStack(spacing: Spacing.s8) {
                    if let badge, badge != "none" {
                        Badge(label: badge.capitalized, tone: badge)
                    }
                    if let weather {
                        Image(systemName: "cloud")
                            .font(.system(size: 14))
                            .foregroundStyle(SemColor.textTertiary)
                        Text(weather)
                            .tokenText(TextStyles.captionL, weight: .medium)
                            .foregroundStyle(SemColor.textTertiary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(SemColor.iconPrimary)
                        .frame(width: 24, height: 24)
                }
            }
            HStack(spacing: Spacing.s16) {
                Avatar(name: name, size: 56)
                VStack(alignment: .leading, spacing: Spacing.s2) {
                    Text(name)
                        .tokenText(TextStyles.bodyL, weight: .semibold)
                        .foregroundStyle(SemColor.textPrimary)
                    if let status {
                        Text(status)
                            .tokenText(TextStyles.bodyM, weight: .regular)
                            .foregroundStyle(SemColor.textSecondary)
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .padding(Spacing.s16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SemColor.surfaceCont)
        .clipShape(RoundedRectangle(cornerRadius: Radius.r16))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.r16)
                .stroke(SemColor.borderBase, lineWidth: 1)
        )
        .shadow(color: SemColor.effectShadow, radius: 4)
        .shadow(color: SemColor.effectShadow, radius: 2)
    }
}
