import Observation

@MainActor
@Observable
final class AppModel {
    enum State: Equatable {
        case configurationRequired(String)
        case ready
    }

    private(set) var state: State
    private(set) var dependencies: AppDependencies?

    init(
        configurationLoader: () throws -> AppConfiguration = {
            try AppConfiguration.load()
        }
    ) {
        do {
            let configuration = try configurationLoader()
            dependencies = AppDependencies(configuration: configuration)
            state = .ready
        } catch {
            dependencies = nil
            state = .configurationRequired(error.localizedDescription)
        }
    }
}
