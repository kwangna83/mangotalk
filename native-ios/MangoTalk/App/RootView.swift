import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(.orange)

                Text("MangoTalk")
                    .font(.largeTitle.bold())
                    .accessibilityIdentifier("native-foundation-title")

                content
            }
            .multilineTextAlignment(.center)
            .padding(24)
            .navigationTitle("MangoTalk")
        }
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .ready:
            ContentUnavailableView(
                "네이티브 기반 준비 완료",
                systemImage: "checkmark.seal.fill",
                description: Text("다음 단계에서 로그인과 채팅 기능을 연결합니다.")
            )
        case let .configurationRequired(message):
            ContentUnavailableView(
                "개발 설정 필요",
                systemImage: "wrench.and.screwdriver.fill",
                description: Text(message)
            )
            .accessibilityIdentifier("configuration-required")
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
            }
        )
}
