import SwiftUI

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
            .contentShape(Rectangle())
    }
}
