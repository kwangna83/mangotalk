import Foundation

protocol UserLocalDataCleaning: Sendable {
    func clear(userID: UUID) async throws
}

actor UserLocalDataStore: UserLocalDataCleaning {
    private let rootDirectory: URL
    private let fileManager: FileManager

    init(
        rootDirectory: URL? = nil,
        fileManager: FileManager = .default
    ) {
        self.fileManager = fileManager
        self.rootDirectory = rootDirectory ?? Self.defaultRootDirectory(fileManager: fileManager)
    }

    func directory(for userID: UUID) -> URL {
        rootDirectory.appending(path: userID.uuidString, directoryHint: .isDirectory)
    }

    func clear(userID: UUID) async throws {
        let userDirectory = directory(for: userID)
        guard fileManager.fileExists(atPath: userDirectory.path) else { return }
        try fileManager.removeItem(at: userDirectory)
    }

    private static func defaultRootDirectory(fileManager: FileManager) -> URL {
        let cachesDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return cachesDirectory
            .appending(path: "MangoTalk", directoryHint: .isDirectory)
            .appending(path: "UserData", directoryHint: .isDirectory)
    }
}
