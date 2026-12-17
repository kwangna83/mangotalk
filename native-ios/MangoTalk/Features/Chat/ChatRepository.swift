import Foundation

struct MessageCursor: Equatable, Sendable {
    let createdAt: Date
    let id: UUID
}

struct ChatMessage: Identifiable, Equatable, Sendable {
    let id: UUID
    let roomID: UUID
    let senderID: UUID
    let clientMessageID: UUID
    let body: String
    let createdAt: Date
}

protocol ChatRepository: Sendable {
    func fetchMessages(
        roomID: UUID,
        before: MessageCursor?,
        limit: Int
    ) async throws -> [ChatMessage]

    func sendMessage(
        roomID: UUID,
        clientMessageID: UUID,
        body: String,
        replyToMessageID: UUID?
    ) async throws -> ChatMessage
}
