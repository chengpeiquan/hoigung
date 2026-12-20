import SwiftUI

struct RowHighlight: View {
    let hovered: Bool
    var pressed = false
    var compact = true

    var body: some View {
        let opacity = compact ? (pressed ? 0.21 : hovered ? 0.15 : 0.09) : (pressed ? 0.14 : hovered ? 0.07 : 0)
        let shape = RoundedRectangle(cornerRadius: compact ? 11 : 18)
        shape
            .fill(.primary.opacity(opacity))
            .overlay {
                shape.strokeBorder(.primary.opacity(hovered ? 0.22 : compact ? 0.08 : 0), lineWidth: 1)
            }
            .animation(.easeOut(duration: 0.12), value: hovered)
    }
}

struct PanelRowStyle: ButtonStyle {
    var compact = true
    @Environment(\.isEnabled) private var enabled
    @State private var hovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, compact ? PanelLayout.cardInset : 17)
            .padding(.vertical, compact ? 9 : 17)
            .frame(maxWidth: .infinity, minHeight: PanelLayout.rowHeight, alignment: .leading)
            .contentShape(.rect(cornerRadius: compact ? 11 : 18))
            .background {
                RowHighlight(hovered: enabled && hovered, pressed: configuration.isPressed, compact: compact)
                    .glassEffect(compact ? .identity : .regular, in: .rect(cornerRadius: 18))
            }
            .onHover { hovered = $0 }
    }
}
