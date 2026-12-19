import Foundation

struct Repository: Identifiable, Hashable, Sendable {
    let root: String
    let name: String
    var id: String { root }
}
