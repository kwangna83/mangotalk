import Supabase

struct AppDependencies: Sendable {
    let supabase: SupabaseClient?
    let authRepository: any AuthRepository
    let profileRepository: any ProfileRepository
    let localDataCleaner: any UserLocalDataCleaning

    init(configuration: AppConfiguration) {
        let client = SupabaseClient(
            supabaseURL: configuration.supabaseURL,
            supabaseKey: configuration.supabasePublishableKey,
            options: SupabaseClientOptions(
                auth: .init(
                    storageKey: "com.mango.mangoTalk.auth.session",
                    emitLocalSessionAsInitialSession: true
                )
            )
        )
        let accountRepository = SupabaseAccountRepository(client: client)
        supabase = client
        authRepository = accountRepository
        profileRepository = accountRepository
        localDataCleaner = UserLocalDataStore()
    }

    init(
        authRepository: any AuthRepository,
        profileRepository: any ProfileRepository,
        localDataCleaner: any UserLocalDataCleaning
    ) {
        supabase = nil
        self.authRepository = authRepository
        self.profileRepository = profileRepository
        self.localDataCleaner = localDataCleaner
    }
}
