import PhotosUI
import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct ProfileEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model

    let user: AppUser

    @State private var nickname: String
    @State private var selectedItem: PhotosPickerItem?
    @State private var avatarSelection: AvatarSelection?
    @State private var previewImage: UIImage?
    @State private var deleteAvatar = false
    @State private var selectionError: String?

    init(user: AppUser) {
        self.user = user
        _nickname = State(initialValue: user.nickname)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("프로필 이미지") {
                    HStack(spacing: 18) {
                        avatarPreview

                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            Label("사진 선택", systemImage: "photo.on.rectangle")
                        }
                    }

                    if user.avatarPath != nil || avatarSelection != nil {
                        Button("프로필 이미지 삭제", role: .destructive) {
                            avatarSelection = nil
                            previewImage = nil
                            selectedItem = nil
                            deleteAvatar = true
                        }
                    }
                }

                Section("닉네임") {
                    TextField("닉네임", text: $nickname)
                        .textContentType(.nickname)
                        .autocorrectionDisabled()
                    Text("앞뒤 공백을 제외하고 2~20자")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("프로필 편집")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") { save() }
                        .disabled(model.isWorking)
                }
            }
            .onChange(of: selectedItem) { _, item in
                guard let item else { return }
                Task { await load(item: item) }
            }
            .alert(
                "사진을 사용할 수 없습니다",
                isPresented: Binding(
                    get: { selectionError != nil },
                    set: { if !$0 { selectionError = nil } }
                ),
                actions: { Button("확인", role: .cancel) {} },
                message: { Text(selectionError ?? "다른 사진을 선택해 주세요.") }
            )
        }
    }

    @ViewBuilder
    private var avatarPreview: some View {
        if let previewImage {
            Image(uiImage: previewImage)
                .resizable()
                .scaledToFill()
                .frame(width: 76, height: 76)
                .clipShape(.circle)
        } else if deleteAvatar {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .foregroundStyle(.secondary)
                .frame(width: 76, height: 76)
        } else {
            ProfileAvatarView(user: user, size: 76)
        }
    }

    private func load(item: PhotosPickerItem) async {
        do {
            guard
                let data = try await item.loadTransferable(type: Data.self),
                let image = UIImage(data: data)
            else {
                throw AvatarValidationError.decodingFailed
            }
            guard let mimeType = mimeType(for: item) else {
                throw AvatarValidationError.unsupportedFormat
            }

            avatarSelection = try AvatarSelection(data: data, mimeType: mimeType)
            previewImage = image
            deleteAvatar = false
        } catch {
            avatarSelection = nil
            previewImage = nil
            selectedItem = nil
            selectionError = error.localizedDescription
        }
    }

    private func mimeType(for item: PhotosPickerItem) -> String? {
        for contentType in item.supportedContentTypes {
            if contentType.conforms(to: .jpeg) { return "image/jpeg" }
            if contentType.conforms(to: .png) { return "image/png" }
            if contentType.preferredMIMEType == "image/webp" { return "image/webp" }
        }
        return nil
    }

    private func save() {
        Task {
            let didUpdate = await model.updateProfile(
                nickname: nickname,
                avatar: avatarSelection,
                deleteAvatar: deleteAvatar
            )
            if didUpdate { dismiss() }
        }
    }
}
