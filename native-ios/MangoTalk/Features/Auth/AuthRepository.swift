import Foundation

struct AppUser: Equatable, Sendable {
    let id: UUID
    let nickname: String
    let avatarPath: String?
}

protocol AuthRepository: Sendable {
    func restoreSession() async throws -> AppUser?
    func signInAnonymously(nickname: String) async throws -> AppUser
    func signOut() async throws
}
