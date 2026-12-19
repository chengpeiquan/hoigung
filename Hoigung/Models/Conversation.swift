import Foundation

struct Conversation: Identifiable, Sendable {
    let id: String
    let title: String
    let path: String
    let updated: Date
}
