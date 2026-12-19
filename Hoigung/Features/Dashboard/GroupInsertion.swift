import SwiftUI

struct GroupInsertion: Equatable {
    let source: SectionID
    let target: SectionID
    let below: Bool

    init?(source: SectionID, point: CGPoint, groups: [SectionID], frames: [SectionID: CGRect]) {
        guard let sourceIndex = groups.firstIndex(of: source),
            let target = groups.min(by: { left, right in
                let leftDistance = frames[left].map { abs(point.y - $0.midY) } ?? .infinity
                let rightDistance = frames[right].map { abs(point.y - $0.midY) } ?? .infinity
                return leftDistance < rightDistance
            }), let frame = frames[target], frame.insetBy(dx: -8, dy: -6).contains(point),
            let targetIndex = groups.firstIndex(of: target)
        else { return nil }
        let below = point.y >= frame.midY
        let destination = targetIndex + (below ? 1 : 0)
        guard destination != sourceIndex, destination != sourceIndex + 1 else { return nil }
        self.source = source
        self.target = target
        self.below = below
    }
}
