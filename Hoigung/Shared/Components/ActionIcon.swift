import SwiftUI

private struct ControlHover: ViewModifier {
    @Environment(\.isEnabled) private var enabled
    @State private var hovered = false

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .fill(.primary.opacity(enabled && hovered ? 0.12 : 0))
                    .allowsHitTesting(false)
            }
            .onHover { hovered = $0 }
            .animation(.easeOut(duration: 0.1), value: hovered)
    }
}

extension View {
    func controlHover() -> some View { modifier(ControlHover()) }
}

struct ActionIcon: View {
    static let size: CGFloat = 24
    let symbol: String
    var tone: HierarchicalShapeStyle = .secondary

    var body: some View {
        Image(systemName: symbol)
            .symbolRenderingMode(.monochrome)
            .font(.system(size: 13, weight: .regular))
            .foregroundStyle(tone)
            .frame(width: Self.size, height: Self.size)
            .controlHover()
    }
}
