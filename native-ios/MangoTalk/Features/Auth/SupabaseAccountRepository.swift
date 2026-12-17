import Foundation
import Supabase

struct SupabaseAccountRepository: AuthRepository, ProfileRepository {
    private static let avatarBucket = "profile-images"

    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func restoreSession() async throws -> AppUser? {
        let session: Session
        do {
            session = try await client.auth.session
        } catch AuthError.sessionMissing {
            return nil
        }

        return try await fetchProfile(userID: session.user.id)
    }

    func signInAnonymously(nickname: String) async throws -> AppUser {
        let normalizedNickname = try NicknameValidator.normalize(nickname)
        let userID: UUID

        if let currentUser = client.auth.currentUser {
            userID = currentUser.id
        } else {
            userID = try await client.auth.signInAnonymously().user.id
        }

        let profile: ProfileDTO = try await client
            .from("profiles")
            .upsert(ProfileUpsertDTO(id: userID, nickname: normalizedNickname))
            .select("id, nickname, avatar_path")
            .single()
            .execute()
            .value

        return map(profile)
    }

    func currentProfile() async throws -> AppUser {
        guard let userID = client.auth.currentUser?.id else {
            throw AuthenticationError.authenticationRequired
        }
        guard let profile = try await fetchProfile(userID: userID) else {
            throw AuthenticationError.profileMissing
        }
        return profile
    }

    func updateProfile(
        nickname: String,
        avatarData: Data?,
        avatarMIMEType: String?,
        deleteAvatar: Bool
    ) async throws -> AppUser {
        let normalizedNickname = try NicknameValidator.normalize(nickname)
        guard let userID = client.auth.currentUser?.id else {
            throw AuthenticationError.authenticationRequired
        }

        let current: ProfileDTO = try await client
            .from("profiles")
            .select("id, nickname, avatar_path")
            .eq("id", value: userID.uuidString)
            .single()
            .execute()
            .value

        var nextAvatarPath = current.avatarPath
        var uploadedAvatarPath: String?

        if let avatarData, let avatarMIMEType {
            let selection = try AvatarSelection(data: avatarData, mimeType: avatarMIMEType)
            let path = avatarPath(userID: userID, mimeType: selection.mimeType)
            try await client.storage
                .from(Self.avatarBucket)
                .upload(
                    path,
                    data: selection.data,
                    options: FileOptions(contentType: selection.mimeType, upsert: false)
                )
            nextAvatarPath = path
            uploadedAvatarPath = path
        } else if deleteAvatar {
            nextAvatarPath = nil
        }

        do {
            let updated: ProfileDTO = try await client
                .from("profiles")
                .update(
                    ProfileUpdateDTO(
                        nickname: normalizedNickname,
                        avatarPath: nextAvatarPath,
                        updatedAt: Date()
                    )
                )
                .eq("id", value: userID.uuidString)
                .select("id, nickname, avatar_path")
                .single()
                .execute()
                .value

            if let oldPath = current.avatarPath, oldPath != nextAvatarPath {
                await removeAvatarIfPossible(path: oldPath)
            }
            return map(updated)
        } catch {
            if let uploadedAvatarPath {
                await removeAvatarIfPossible(path: uploadedAvatarPath)
            }
            throw error
        }
    }

    func signOut() async throws {
        try await client.auth.signOut(scope: .local)
    }

    private func fetchProfile(userID: UUID) async throws -> AppUser? {
        let profile: ProfileDTO? = try await client
            .from("profiles")
            .select("id, nickname, avatar_path")
            .eq("id", value: userID.uuidString)
            .maybeSingle()
            .execute()
            .value
        return profile.map { map($0) }
    }

    private func map(_ profile: ProfileDTO) -> AppUser {
        let avatarURL = profile.avatarPath.flatMap { path in
            try? client.storage.from(Self.avatarBucket).getPublicURL(path: path)
        }
        return AppUser(
            id: profile.id,
            nickname: profile.nickname,
            avatarPath: profile.avatarPath,
            avatarURL: avatarURL
        )
    }

    private func avatarPath(userID: UUID, mimeType: String) -> String {
        let fileExtension = switch mimeType {
        case "image/jpeg": "jpg"
        case "image/png": "png"
        case "image/webp": "webp"
        default: "bin"
        }
        return "\(userID.uuidString)/\(UUID().uuidString).\(fileExtension)"
    }

    private func removeAvatarIfPossible(path: String) async {
        do {
            try await client.storage.from(Self.avatarBucket).remove(paths: [path])
        } catch {
            // A valid profile update must not be rolled back when old-file cleanup fails.
        }
    }
}

private struct ProfileDTO: Decodable, Sendable {
    let id: UUID
    let nickname: String
    let avatarPath: String?

    enum CodingKeys: String, CodingKey {
        case id
        case nickname
        case avatarPath = "avatar_path"
    }
}

private struct ProfileUpsertDTO: Encodable, Sendable {
    let id: UUID
    let nickname: String
}

private struct ProfileUpdateDTO: Encodable, Sendable {
    let nickname: String
    let avatarPath: String?
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case nickname
        case avatarPath = "avatar_path"
        case updatedAt = "updated_at"
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(nickname, forKey: .nickname)
        if let avatarPath {
            try container.encode(avatarPath, forKey: .avatarPath)
        } else {
            try container.encodeNil(forKey: .avatarPath)
        }
        try container.encode(updatedAt, forKey: .updatedAt)
    }
}
