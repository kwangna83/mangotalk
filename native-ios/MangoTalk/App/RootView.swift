import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("MangoTalk")
                .toolbarTitleDisplayMode(.inline)
        }
        .alert(
            "확인이 필요합니다",
            isPresented: Binding(
                get: { model.errorMessage != nil },
                set: { if !$0 { model.dismissError() } }
            ),
            actions: {
                Button("확인") { model.dismissError() }
            },
            message: {
                Text(model.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
            }
        )
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            ProgressView("로그인 상태를 확인하고 있어요…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .signedOut:
            NicknameView()
        case let .signedIn(user):
            SignedInHomeView(user: user)
        case let .configurationRequired(message):
            VStack(spacing: 20) {
                Text("MangoTalk")
                    .font(.largeTitle.bold())
                    .accessibilityIdentifier("native-foundation-title")
                ContentUnavailableView(
                    "개발 설정 필요",
                    systemImage: "wrench.and.screwdriver.fill",
                    description: Text(message)
                )
                .accessibilityIdentifier("configuration-required")
            }
            .padding(24)
        }
    }
}

#Preview {
    RootView()
        .environment(
            AppModel {
                AppConfiguration(
                    supabaseURL: URL(string: "https://example.supabase.co")!,
                    supabasePublishableKey: "preview-key"
                )
            },
            autoStart: false
        )
}
