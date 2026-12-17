import Observation

@MainActor
@Observable
final class AppModel {
    enum State: Equatable {
        case configurationRequired(String)
        case loading
        case signedOut
        case signedIn(AppUser)
    }

    private(set) var state: State
    private(set) var dependencies: AppDependencies?
    private(set) var isWorking = false
    var errorMessage: String?

    init(
        configurationLoader: () throws -> AppConfiguration = {
            try AppConfiguration.load()
        },
        autoStart: Bool = true
    ) {
        do {
            let configuration = try configurationLoader()
            dependencies = AppDependencies(configuration: configuration)
            state = .loading
        } catch {
            dependencies = nil
            state = .configurationRequired(error.localizedDescription)
        }

        if autoStart, dependencies != nil {
            Task { await restoreSession() }
        }
    }

    init(dependencies: AppDependencies, autoStart: Bool = true) {
        self.dependencies = dependencies
        state = .loading
        if autoStart {
            Task { await restoreSession() }
        }
    }

    func restoreSession() async {
        guard let dependencies else { return }
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            if let user = try await dependencies.authRepository.restoreSession() {
                state = .signedIn(user)
            } else {
                state = .signedOut
            }
        } catch {
            state = .signedOut
            errorMessage = "세션을 복원하지 못했습니다. 네트워크를 확인하고 다시 시도해 주세요."
        }
    }

    func signIn(nickname: String) async {
        guard let dependencies else { return }
        do {
            _ = try NicknameValidator.normalize(nickname)
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            state = .signedIn(
                try await dependencies.authRepository.signInAnonymously(nickname: nickname)
            )
        } catch {
            state = .signedOut
            errorMessage = "접속하지 못했습니다. 잠시 후 다시 시도해 주세요."
        }
    }

    func updateProfile(
        nickname: String,
        avatar: AvatarSelection?,
        deleteAvatar: Bool
    ) async -> Bool {
        guard let dependencies else { return false }
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            let user = try await dependencies.profileRepository.updateProfile(
                nickname: nickname,
                avatarData: avatar?.data,
                avatarMIMEType: avatar?.mimeType,
                deleteAvatar: deleteAvatar
            )
            state = .signedIn(user)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func signOut() async {
        guard let dependencies else { return }
        let userID = currentUser?.id
        isWorking = true
        errorMessage = nil
        defer {
            state = .signedOut
            isWorking = false
        }

        do {
            try await dependencies.authRepository.signOut()
        } catch {
            errorMessage = "로그아웃은 완료했지만 서버 연결을 확인하지 못했습니다."
        }

        if let userID {
            do {
                try await dependencies.localDataCleaner.clear(userID: userID)
            } catch {
                errorMessage = "로그아웃했지만 일부 임시 데이터를 정리하지 못했습니다."
            }
        }
    }

    var currentUser: AppUser? {
        guard case let .signedIn(user) = state else { return nil }
        return user
    }

    func dismissError() {
        errorMessage = nil
    }
}
