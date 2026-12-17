import SwiftUI

struct NicknameView: View {
    @Environment(AppModel.self) private var model
    @State private var nickname = ""
    @FocusState private var nicknameFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Spacer(minLength: 40)

                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(.orange)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 8) {
                    Text("반가워요!")
                        .font(.largeTitle.bold())
                    Text("채팅에서 사용할 닉네임을 알려주세요.")
                        .foregroundStyle(.secondary)
                }

                TextField("닉네임", text: $nickname)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.nickname)
                    .submitLabel(.go)
                    .focused($nicknameFocused)
                    .onSubmit(submit)
                    .padding(14)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))
                    .accessibilityIdentifier("nickname-field")

                Text("앞뒤 공백을 제외하고 2~20자")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button(action: submit) {
                    HStack {
                        if model.isWorking {
                            ProgressView()
                                .tint(.white)
                        }
                        Text("채팅 시작하기")
                        Image(systemName: "arrow.right")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(.orange)
                .disabled(model.isWorking)
                .accessibilityIdentifier("start-chat-button")

                Button("세션 복원 다시 시도") {
                    Task { await model.restoreSession() }
                }
                .frame(maxWidth: .infinity)
                .disabled(model.isWorking)
            }
            .frame(maxWidth: 440)
            .padding(28)
            .frame(maxWidth: .infinity)
        }
        .onAppear { nicknameFocused = true }
    }

    private func submit() {
        Task { await model.signIn(nickname: nickname) }
    }
}
