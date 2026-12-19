import SwiftUI

struct RowHighlight: View {
    let hovered: Bool
    var pressed = false
    var compact = true

    var body: some View {
        let opacity = compact ? (pressed ? 0.21 : hovered ? 0.15 : 0.09) : (pressed ? 0.2 : hovered ? 0.075 : 0)
        let shape = RoundedRectangle(cornerRadius: compact ? 11 : 18)
        shape
            .fill(.primary.opacity(opacity))
            .overlay {
                if compact {
                    shape.strokeBorder(.primary.opacity(hovered ? 0.14 : 0.08), lineWidth: 0.5)
                }
            }
    }
}

struct PanelRowStyle: ButtonStyle {
    @State private var hovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, PanelLayout.cardInset)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, minHeight: PanelLayout.rowHeight, alignment: .leading)
            .contentShape(Rectangle())
            .background { RowHighlight(hovered: hovered, pressed: configuration.isPressed) }
            .onHover { hovered = $0 }
    }
}
