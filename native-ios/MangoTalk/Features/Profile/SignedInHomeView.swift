import SwiftUI

struct SignedInHomeView: View {
    @Environment(AppModel.self) private var model
    let user: AppUser

    @State private var isEditingProfile = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ProfileAvatarView(user: user, size: 88)

            VStack(spacing: 6) {
                Text(user.nickname)
                    .font(.title2.bold())
                    .accessibilityIdentifier("signed-in-nickname")
                Text("로그인과 프로필 연결이 완료됐습니다.")
                    .foregroundStyle(.secondary)
            }

            ContentUnavailableView(
                "채팅 연결 준비 중",
                systemImage: "message.badge",
                description: Text("다음 구현 단계에서 기존 공용 채팅방을 연결합니다.")
            )

            Spacer()
        }
        .padding(24)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("프로필 편집", systemImage: "person.crop.circle") {
                        isEditingProfile = true
                    }
                    Button("로그아웃", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive) {
                        Task { await model.signOut() }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel("계정 메뉴")
            }
        }
        .sheet(isPresented: $isEditingProfile) {
            ProfileEditorView(user: user)
        }
    }
}

struct ProfileAvatarView: View {
    let user: AppUser
    let size: CGFloat

    var body: some View {
        Group {
            if let avatarURL = user.avatarURL {
                AsyncImage(url: avatarURL) { phase in
                    switch phase {
                    case let .success(image):
                        image.resizable().scaledToFill()
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .accessibilityLabel("\(user.nickname)의 프로필 이미지")
    }

    private var placeholder: some View {
        ZStack {
            Circle().fill(.orange.opacity(0.2))
            Text(String(user.nickname.prefix(1)))
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundStyle(.orange)
        }
    }
}
