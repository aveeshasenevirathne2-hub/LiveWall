import SwiftUI

extension View {
    /// Liquid Glass card.
    func glassCard<S: Shape>(in shape: S, tint: Color = .white.opacity(0.05)) -> some View {
        self.glassEffect(.regular.tint(tint), in: shape)
    }

    /// Glass button.
    func glassButton() -> some View {
        self.buttonStyle(.glass)
    }

    /// Prominent glass button.
    func glassProminentButton() -> some View {
        self.buttonStyle(.glassProminent)
    }
}

/// Groups glass elements together so they blend and react as one.
struct GlassGroup<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        GlassEffectContainer(spacing: spacing) {
            content
        }
    }
}
