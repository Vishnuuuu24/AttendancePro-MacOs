import SwiftUI

struct APBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(.sRGB, red: 0.06, green: 0.07, blue: 0.10, opacity: 1),
                    Color(.sRGB, red: 0.10, green: 0.11, blue: 0.14, opacity: 1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.blue.opacity(0.26), .clear],
                        center: .center,
                        startRadius: 12,
                        endRadius: 420
                    )
                )
                .frame(width: 560, height: 560)
                .offset(x: -180, y: -220)
                .blur(radius: 10)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.indigo.opacity(0.22), .clear],
                        center: .center,
                        startRadius: 12,
                        endRadius: 450
                    )
                )
                .frame(width: 620, height: 620)
                .offset(x: 230, y: 200)
                .blur(radius: 20)
        }
        .ignoresSafeArea()
    }
}

private struct APPanelModifier: ViewModifier {
    var padding: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.12), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.14), radius: 16, y: 8)
    }
}

extension View {
    func apPanel(padding: CGFloat = 16) -> some View {
        modifier(APPanelModifier(padding: padding))
    }
}

struct APHeaderBlock: View {
    let title: String
    let subtitle: String
    var icon: String

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: icon)
                .font(.title3.weight(.bold))
                .foregroundStyle(.tint)
                .frame(width: 38, height: 38)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title.weight(.bold))
                Text(subtitle)
                    .font(.callout.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .apPanel(padding: 14)
    }
}

struct APMetricTile: View {
    let title: String
    let value: String
    let symbol: String
    var tint: Color = .accentColor

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.callout.weight(.bold))
                .foregroundStyle(tint)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title3.weight(.bold))
                    .lineLimit(1)
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(11)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct APSectionTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title3.weight(.semibold))
            .foregroundStyle(.secondary)
            .textCase(nil)
    }
}

enum APAttendanceStyle {
    static func color(for value: Double) -> Color {
        if value >= 85 { return .green }
        if value >= 75 { return .orange }
        return .red
    }
}
