import SwiftUI

enum PanelLayout {
    static let width: CGFloat = 310
    static let inset: CGFloat = 14
    static let gap: CGFloat = 8
    static let controlHeight: CGFloat = 30
    static let rowHeight: CGFloat = 60
    static let rowSpacing: CGFloat = 7
    static let cardInset: CGFloat = 12
    static let dividerHeight: CGFloat = 1
    static let rowInset: CGFloat = 8
    static let listInset: CGFloat = 4
    static let searchThreshold = 10

    static func height(cardCount: Int) -> CGFloat {
        let rows = CGFloat(min(6, cardCount == 0 ? 3 : max(2, cardCount)))
        let controls: CGFloat = cardCount >= searchThreshold ? 3 : 2
        let header = gap + controls * (controlHeight + gap) + dividerHeight + gap
        let list = rows * rowHeight + (rows - 1) * rowSpacing + listInset * 2
        return header + list
    }
}
