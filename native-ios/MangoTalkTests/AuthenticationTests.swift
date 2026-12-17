import Foundation
import XCTest
@testable import MangoTalk

final class AuthenticationTests: XCTestCase {
    func testNicknameNormalizationTrimsWhitespace() throws {
        XCTAssertEqual(try NicknameValidator.normalize("  망고  "), "망고")
    }

    func testNicknameNormalizationRejectsInvalidLength() {
        XCTAssertThrowsError(try NicknameValidator.normalize(" A ")) { error in
            XCTAssertEqual(error as? NicknameValidationError, .invalidLength)
        }
    }

    func testAvatarSelectionRejectsOversizedData() {
        XCTAssertThrowsError(
            try AvatarSelection(
                data: Data(count: AvatarSelection.maximumByteCount + 1),
                mimeType: "image/jpeg"
            )
        ) { error in
            XCTAssertEqual(error as? AvatarValidationError, .fileTooLarge)
        }
    }

    func testAvatarSelectionRejectsUnsupportedMIMEType() {
        XCTAssertThrowsError(
            try AvatarSelection(data: Data([0x01]), mimeType: "image/gif")
        ) { error in
            XCTAssertEqual(error as? AvatarValidationError, .unsupportedFormat)
        }
    }

    func testAvatarSelectionRejectsUndecodableData() {
        XCTAssertThrowsError(
            try AvatarSelection(data: Data([0x01]), mimeType: "image/png")
        ) { error in
            XCTAssertEqual(error as? AvatarValidationError, .decodingFailed)
        }
    }

    @MainActor
    func testRestoresExistingSession() async {
        let user = makeUser(nickname: "망고")
        let repository = FakeAccountRepository(restoredUser: user)
        let model = makeModel(repository: repository)

        await model.restoreSession()

        XCTAssertEqual(model.state, .signedIn(user))
        XCTAssertNil(model.errorMessage)
    }

    @MainActor
    func testRestoreCanRetryAfterNetworkFailure() async {
        let user = makeUser(nickname: "재접속")
        let repository = FakeAccountRepository(
            restoredUser: user,
            restoreFailuresRemaining: 1
        )
        let model = makeModel(repository: repository)

        await model.restoreSession()
        XCTAssertEqual(model.state, .signedOut)
        XCTAssertNotNil(model.errorMessage)

        await model.restoreSession()
        XCTAssertEqual(model.state, .signedIn(user))
        XCTAssertNil(model.errorMessage)
    }

    @MainActor
    func testAnonymousSignInTransitionsToSignedIn() async {
        let repository = FakeAccountRepository(restoredUser: nil)
        let model = makeModel(repository: repository)

        await model.signIn(nickname: "  새망고  ")

        let lastNickname = await repository.lastSignInNickname()
        XCTAssertEqual(model.currentUser?.nickname, "새망고")
        XCTAssertEqual(lastNickname, "새망고")
    }

    @MainActor
    func testProfileUpdateRefreshesCurrentUser() async throws {
        let original = makeUser(nickname: "망고")
        let repository = FakeAccountRepository(restoredUser: original)
        let model = makeModel(repository: repository)
        await model.restoreSession()

        let avatar = try AvatarSelection(data: onePixelPNGData(), mimeType: "image/png")
        let updated = await model.updateProfile(
            nickname: "망고톡",
            avatar: avatar,
            deleteAvatar: false
        )

        let lastMIMEType = await repository.lastAvatarMIMEType()
        XCTAssertTrue(updated)
        XCTAssertEqual(model.currentUser?.nickname, "망고톡")
        XCTAssertEqual(lastMIMEType, "image/png")
    }

    @MainActor
    func testSignOutClearsUserLocalData() async {
        let user = makeUser(nickname: "망고")
        let repository = FakeAccountRepository(restoredUser: user)
        let cleaner = FakeUserLocalDataCleaner()
        let model = makeModel(repository: repository, cleaner: cleaner)
        await model.restoreSession()

        await model.signOut()

        let clearedUserIDs = await cleaner.clearedUserIDs()
        let signOutCalls = await repository.signOutCallCount()
        XCTAssertEqual(model.state, .signedOut)
        XCTAssertEqual(clearedUserIDs, [user.id])
        XCTAssertEqual(signOutCalls, 1)
    }

    private func makeUser(nickname: String) -> AppUser {
        AppUser(
            id: UUID(),
            nickname: nickname,
            avatarPath: nil,
            avatarURL: nil
        )
    }

    private func onePixelPNGData() throws -> Data {
        try XCTUnwrap(
            Data(
                base64Encoded:
                    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
            )
        )
    }

    @MainActor
    private func makeModel(
        repository: FakeAccountRepository,
        cleaner: FakeUserLocalDataCleaner = FakeUserLocalDataCleaner()
    ) -> AppModel {
        AppModel(
            dependencies: AppDependencies(
                authRepository: repository,
                profileRepository: repository,
                localDataCleaner: cleaner
            ),
            autoStart: false
        )
    }
}

private enum FakeNetworkError: Error {
    case unavailable
}

private actor FakeAccountRepository: AuthRepository, ProfileRepository {
    private var user: AppUser?
    private var restoreFailuresRemaining: Int
    private var signInNicknameValue: String?
    private var avatarMIMETypeValue: String?
    private var signOutCalls = 0

    init(restoredUser: AppUser?, restoreFailuresRemaining: Int = 0) {
        user = restoredUser
        self.restoreFailuresRemaining = restoreFailuresRemaining
    }

    func restoreSession() async throws -> AppUser? {
        if restoreFailuresRemaining > 0 {
            restoreFailuresRemaining -= 1
            throw FakeNetworkError.unavailable
        }
        return user
    }

    func signInAnonymously(nickname: String) async throws -> AppUser {
        let normalized = try NicknameValidator.normalize(nickname)
        signInNicknameValue = normalized
        let signedInUser = AppUser(
            id: UUID(),
            nickname: normalized,
            avatarPath: nil,
            avatarURL: nil
        )
        user = signedInUser
        return signedInUser
    }

    func currentProfile() async throws -> AppUser {
        guard let user else { throw AuthenticationError.profileMissing }
        return user
    }

    func updateProfile(
        nickname: String,
        avatarData: Data?,
        avatarMIMEType: String?,
        deleteAvatar: Bool
    ) async throws -> AppUser {
        guard let currentUser = user else { throw AuthenticationError.profileMissing }
        let updated = AppUser(
            id: currentUser.id,
            nickname: try NicknameValidator.normalize(nickname),
            avatarPath: deleteAvatar ? nil : currentUser.avatarPath,
            avatarURL: nil
        )
        avatarMIMETypeValue = avatarMIMEType
        user = updated
        return updated
    }

    func signOut() async {
        signOutCalls += 1
        user = nil
    }

    func lastSignInNickname() -> String? { signInNicknameValue }
    func lastAvatarMIMEType() -> String? { avatarMIMETypeValue }
    func signOutCallCount() -> Int { signOutCalls }
}

private actor FakeUserLocalDataCleaner: UserLocalDataCleaning {
    private var userIDs: [UUID] = []

    func clear(userID: UUID) async {
        userIDs.append(userID)
    }

    func clearedUserIDs() -> [UUID] { userIDs }
}
