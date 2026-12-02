// Spike S4: shows generated tokens so a screenshot can prove they render.
// Throwaway. The real specimen screens are screen files (task F-11).

import SwiftUI

struct TokenSpecimenView: View {
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 6)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("fonts registered: \(FontLoader.registered)")
                    .font(.system(size: 10))
                    .foregroundStyle(SemColor.textTertiary)

                section("Weights") {
                    VStack(alignment: .leading, spacing: 4) {
                        weightRow("Brygada 1918", 24, [("500", .medium), ("600", .semibold), ("700", .bold)])
                        weightRow("Hanken Grotesk", 16, [("400", .regular), ("500", .medium), ("600", .semibold)])
                    }
                }

                section("Text styles") {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(TextStyles.all.prefix(15).enumerated()), id: \.offset) { _, item in
                            Text("\(item.name)  \(Int(item.style.size))")
                                .font(.custom(item.style.family, fixedSize: item.style.size))
                                .tracking(item.style.tracking)
                                .foregroundStyle(SemColor.textPrimary)
                                .lineLimit(1)
                        }
                    }
                }

                section("Brand ramps") {
                    LazyVGrid(columns: columns, spacing: 6) {
                        ForEach(Array(BrandColor.all.enumerated()), id: \.offset) { _, item in
                            swatch(item.color, label: shortName(item.name))
                        }
                    }
                }

                section("Semantic colours") {
                    LazyVGrid(columns: columns, spacing: 6) {
                        ForEach(Array(SemColor.all.enumerated()), id: \.offset) { _, item in
                            swatch(item.color, label: shortName(item.name))
                        }
                    }
                }

                section("Spacing") {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(Spacing.all.prefix(14).enumerated()), id: \.offset) { _, item in
                            HStack(spacing: 8) {
                                Text(item.name)
                                    .font(.system(size: 10))
                                    .foregroundStyle(SemColor.textTertiary)
                                    .frame(width: 28, alignment: .trailing)
                                Rectangle()
                                    .fill(SemColor.accentBrandBase)
                                    .frame(width: max(item.value, 1), height: 8)
                            }
                        }
                    }
                }

                section("Radius") {
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(Array(Radius.all.enumerated()), id: \.offset) { _, item in
                            VStack(spacing: 2) {
                                RoundedRectangle(cornerRadius: min(item.value, 24))
                                    .fill(SemColor.accentBrandSubtle)
                                    .frame(width: 48, height: 48)
                                Text(item.name)
                                    .font(.system(size: 9))
                                    .foregroundStyle(SemColor.textTertiary)
                            }
                        }
                    }
                }
            }
            .padding(Spacing.s16)
        }
        .background(SemColor.surfaceBase)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(SemColor.textSecondary)
            content()
        }
    }

    private func swatch(_ color: Color, label: String) -> some View {
        VStack(spacing: 2) {
            RoundedRectangle(cornerRadius: Radius.r8)
                .fill(color)
                .frame(height: 32)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.r8)
                        .stroke(SemColor.borderBase, lineWidth: 0.5)
                )
            Text(label)
                .font(.system(size: 7))
                .foregroundStyle(SemColor.textTertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }

    private func weightRow(_ family: String, _ size: CGFloat, _ weights: [(String, Font.Weight)]) -> some View {
        HStack(spacing: 14) {
            ForEach(Array(weights.enumerated()), id: \.offset) { _, item in
                Text("Mommy \(item.0)")
                    .font(.custom(family, fixedSize: size).weight(item.1))
                    .foregroundStyle(SemColor.textPrimary)
            }
        }
    }

    private func shortName(_ name: String) -> String {
        name.split(separator: ".").dropFirst().joined(separator: ".")
    }
}
