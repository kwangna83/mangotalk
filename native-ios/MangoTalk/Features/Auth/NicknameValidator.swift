import Foundation

enum NicknameValidator {
    static func normalize(_ nickname: String) throws -> String {
        let normalized = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (2 ... 20).contains(normalized.count) else {
            throw NicknameValidationError.invalidLength
        }
        return normalized
    }
}

enum NicknameValidationError: LocalizedError, Equatable {
    case invalidLength

    var errorDescription: String? {
        "닉네임은 앞뒤 공백을 제외하고 2~20자로 입력해 주세요."
    }
}
