import SwiftUI

struct FormSheet<Content: View, Actions: View>: View {
    let title: String
    var width: CGFloat = 410
    @ViewBuilder let content: Content
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            content
            HStack(spacing: 8) { actions }
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(24)
        .frame(width: width)
    }
}

struct RemovalSheet: View {
    let title: String
    let message: String
    let actionTitle: String
    let confirm: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        FormSheet(title: title) {
            Text(message).fixedSize(horizontal: false, vertical: true)
        } actions: {
            Button(String(localized: "Cancel")) { dismiss() }.keyboardShortcut(.cancelAction)
            Button(role: .destructive) {
                dismiss()
                confirm()
            } label: {
                Text(actionTitle).foregroundStyle(.red)
            }
        }
    }
}
