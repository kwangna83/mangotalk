import Foundation

protocol ProfileRepository: Sendable {
    func updateProfile(
        nickname: String,
        avatarData: Data?,
        avatarMIMEType: String?,
        deleteAvatar: Bool
    ) async throws -> AppUser
}
