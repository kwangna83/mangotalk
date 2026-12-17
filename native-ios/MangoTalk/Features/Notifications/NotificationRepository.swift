import Foundation

enum PushPermissionStatus: Equatable, Sendable {
    case notDetermined
    case denied
    case authorized
}

protocol NotificationRepository: Sendable {
    func permissionStatus() async -> PushPermissionStatus
    func requestPermission() async throws -> PushPermissionStatus
    func registerCurrentInstallation() async throws
    func unregisterCurrentInstallation() async
}
