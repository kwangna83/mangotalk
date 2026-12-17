import Foundation

struct AppConfiguration: Equatable, Sendable {
    let supabaseURL: URL
    let supabasePublishableKey: String

    static func load(bundle: Bundle = .main) throws -> AppConfiguration {
        try load(infoDictionary: bundle.infoDictionary ?? [:])
    }

    static func load(infoDictionary: [String: Any]) throws -> AppConfiguration {
        guard
            let rawURL = infoDictionary["SupabaseURL"] as? String,
            !rawURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let url = URL(string: rawURL),
            let scheme = url.scheme,
            scheme == "https",
            url.host != nil
        else {
            throw AppConfigurationError.invalidSupabaseURL
        }

        guard
            let key = infoDictionary["SupabasePublishableKey"] as? String,
            !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            throw AppConfigurationError.missingSupabasePublishableKey
        }

        return AppConfiguration(
            supabaseURL: url,
            supabasePublishableKey: key
        )
    }
}

enum AppConfigurationError: LocalizedError, Equatable {
    case invalidSupabaseURL
    case missingSupabasePublishableKey

    var errorDescription: String? {
        switch self {
        case .invalidSupabaseURL:
            "Config/Local.xcconfig에 유효한 HTTPS Supabase URL을 설정해 주세요."
        case .missingSupabasePublishableKey:
            "Config/Local.xcconfig에 Supabase publishable key를 설정해 주세요."
        }
    }
}
