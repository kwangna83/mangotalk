import Foundation

struct AppUser: Equatable, Sendable {
    let id: UUID
    let nickname: String
    let avatarPath: String?
    let avatarURL: URL?
}

protocol AuthRepository: Sendable {
    func restoreSession() async throws -> AppUser?
    func signInAnonymously(nickname: String) async throws -> AppUser
    func signOut() async throws
}

enum AuthenticationError: LocalizedError, Equatable {
    case authenticationRequired
    case profileMissing

    var errorDescription: String? {
        switch self {
        case .authenticationRequired:
            "로그인이 필요합니다."
        case .profileMissing:
            "프로필을 찾지 못했습니다. 다시 로그인해 주세요."
        }
    }
}
