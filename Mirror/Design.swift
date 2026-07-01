import SwiftUI
import UIKit

// MARK: - Minimalist, Apple-native color system
// Flat surfaces, system semantic colors (so Light AND Dark both look right),
// a single Apple-blue accent. No gradients, no emoji anywhere.

extension Color {
    static let mirrorAccent = Color(red: 0.0, green: 0.478, blue: 1.0) // #007AFF
    static let mirrorCard = Color(uiColor: .secondarySystemBackground)
    static let mirrorCard2 = Color(uiColor: .tertiarySystemBackground)
    static let mirrorField = Color(uiColor: .tertiarySystemFill)
    static let mirrorHair = Color(uiColor: .separator)
}

extension View {
    func mirrorCard(cornerRadius: CGFloat = 20) -> some View {
        self.padding(16)
            .background(Color.mirrorCard, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    func prominentButton() -> some View { self.buttonStyle(FilledAccentButtonStyle()) }
    func softButton() -> some View { self.buttonStyle(SoftButtonStyle()) }
}

struct FilledAccentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 13)
            .padding(.horizontal, 22)
            .background(Color.mirrorAccent, in: Capsule())
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SoftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.medium))
            .foregroundStyle(Color.mirrorAccent)
            .padding(.vertical, 12)
            .padding(.horizontal, 18)
            .background(Color.mirrorCard, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct MirrorBackground: View {
    var body: some View { Color(uiColor: .systemBackground).ignoresSafeArea() }
}

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func soft() { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
}

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
