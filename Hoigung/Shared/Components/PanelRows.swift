import SwiftUI

struct PanelRows<Item: Identifiable, Row: View>: View {
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        ScrollView {
            LazyVStack(spacing: PanelLayout.rowSpacing) {
                ForEach(items) { item in row(item) }
            }
            .padding(.horizontal, PanelLayout.inset)
            .padding(.bottom, PanelLayout.listInset)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }
}
