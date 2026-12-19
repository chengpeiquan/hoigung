import SwiftUI

private struct ToolbarFade: NSViewRepresentable {
    private static let mask = NSImage(size: NSSize(width: 1, height: 128), flipped: false) { bounds in
        let gradient = NSGradient(colors: [
            .clear, .black.withAlphaComponent(0.18),
            .black.withAlphaComponent(0.8), .black, .black,
        ])
        gradient?.draw(in: bounds, angle: 90)
        return true
    }

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .headerView
        view.blendingMode = .withinWindow
        view.maskImage = Self.mask
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {}
}

struct DetailPage<Content: View>: View {
    @ViewBuilder let content: Content
    @State private var topInset: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(22)
        }
        .scrollEdgeEffectHidden(true, for: .top)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentInsets.top
        } action: { _, inset in
            topInset = inset
        }
        .overlay(alignment: .top) {
            ToolbarFade()
                .frame(height: topInset + 56)
                .offset(y: -topInset)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
