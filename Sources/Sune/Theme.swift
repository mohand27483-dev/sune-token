import SwiftUI

enum Theme {
    static let crimson = Color(red: 0.85, green: 0.11, blue: 0.20)
    static let blood   = Color(red: 0.55, green: 0.05, blue: 0.12)
    static let ember   = Color(red: 1.00, green: 0.33, blue: 0.30)
    static let ink     = Color(red: 0.05, green: 0.04, blue: 0.05)
    static let surface = Color.white.opacity(0.055)
    static let stroke  = Color.white.opacity(0.09)

    static var bg: LinearGradient {
        LinearGradient(colors: [Color(red:0.10,green:0.03,blue:0.05), ink, .black],
                       startPoint: .top, endPoint: .bottom)
    }
    static var accent: LinearGradient {
        LinearGradient(colors: [ember, crimson, blood], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

struct GlassCard: ViewModifier {
    var radius: CGFloat = 22
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(LinearGradient(colors: [Theme.crimson.opacity(0.5), Theme.stroke],
                                           startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            )
    }
}
extension View { func glass(_ r: CGFloat = 22) -> some View { modifier(GlassCard(radius: r)) } }

struct Pressable: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct BrandFooter: View {
    @AppStorage("handle") private var handle = "Sune"
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "seal.fill").font(.system(size: 9))
            Text("حقوق").foregroundStyle(.secondary)
            Text(handle).fontWeight(.semibold).foregroundStyle(Theme.ember)
        }
        .font(.caption2).padding(.vertical, 18)
    }
}
