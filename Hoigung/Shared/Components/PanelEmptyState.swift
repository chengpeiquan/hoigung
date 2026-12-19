import SwiftUI

struct PanelEmptyState: View {
    let message: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage).font(.system(size: 24)).accessibilityHidden(true)
            Text(message).font(.system(size: 13)).multilineTextAlignment(.center)
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, PanelLayout.inset)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
