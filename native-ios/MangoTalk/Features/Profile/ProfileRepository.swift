import Foundation
import ImageIO

protocol ProfileRepository: Sendable {
    func currentProfile() async throws -> AppUser
    func updateProfile(
        nickname: String,
        avatarData: Data?,
        avatarMIMEType: String?,
        deleteAvatar: Bool
    ) async throws -> AppUser
}

struct AvatarSelection: Equatable, Sendable {
    static let maximumByteCount = 5 * 1_024 * 1_024

    let data: Data
    let mimeType: String

    init(data: Data, mimeType: String) throws {
        guard data.count <= Self.maximumByteCount else {
            throw AvatarValidationError.fileTooLarge
        }
        guard Self.supportedMIMETypes.contains(mimeType) else {
            throw AvatarValidationError.unsupportedFormat
        }
        guard CGImageSourceCreateWithData(data as CFData, nil) != nil else {
            throw AvatarValidationError.decodingFailed
        }
        self.data = data
        self.mimeType = mimeType
    }

    static let supportedMIMETypes = ["image/jpeg", "image/png", "image/webp"]
}

enum AvatarValidationError: LocalizedError, Equatable {
    case fileTooLarge
    case unsupportedFormat
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .fileTooLarge:
            "프로필 이미지는 5MB 이하여야 합니다."
        case .unsupportedFormat:
            "JPEG, PNG 또는 WebP 이미지를 선택해 주세요."
        case .decodingFailed:
            "선택한 이미지를 읽을 수 없습니다."
        }
    }
}
