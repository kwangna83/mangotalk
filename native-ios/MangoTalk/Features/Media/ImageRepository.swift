import Foundation

struct SelectedImage: Equatable, Sendable {
    let data: Data
    let fileName: String
    let mimeType: String
    let pixelWidth: Int
    let pixelHeight: Int
}

protocol ImageRepository: Sendable {
    func sendImage(
        roomID: UUID,
        clientMessageID: UUID,
        image: SelectedImage
    ) async throws -> ChatMessage
}
