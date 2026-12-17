import Supabase

@MainActor
final class AppDependencies {
    let supabase: SupabaseClient

    init(configuration: AppConfiguration) {
        supabase = SupabaseClient(
            supabaseURL: configuration.supabaseURL,
            supabaseKey: configuration.supabasePublishableKey
        )
    }
}
