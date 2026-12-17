## 1. 설계 확정과 구현 승인

- [x] 1.1 proposal, design 및 5개 capability spec을 사용자와 검토한다
- [ ] 1.2 최소 지원 iOS 버전과 실제 테스트 기기 범위를 확정한다
- [ ] 1.3 최종 bundle ID와 Apple Developer Team을 확정한다
- [x] 1.4 TestFlight용 Supabase staging 사용 여부를 확정한다
- [x] 1.5 첫 내부 TestFlight에 포함할 기능 범위를 확정한다
- [x] 1.6 애플리케이션 소스 수정에 대한 명시적 구현 승인을 기록한다

## 2. SwiftUI 프로젝트 기반

- [x] 2.1 저장소의 `native-ios`에 독립 Xcode project와 app target을 생성한다
- [x] 2.2 unit test target과 UI test target을 추가한다
- [x] 2.3 App, Core 및 기능별 디렉터리와 dependency 조립 경계를 구성한다
- [x] 2.4 Supabase Swift와 Firebase iOS SDK 의존성을 고정 버전으로 추가한다
- [x] 2.5 환경별 공개 설정을 xcconfig 또는 생성 설정으로 주입하고 secret 제외 규칙을 추가한다
- [x] 2.6 WebView와 Flutter runtime이 앱 dependency 및 실행 경로에 없음을 검증한다
- [x] 2.7 기존 Flutter Web build가 변경 전과 동일하게 성공하는지 확인한다

## 3. 인증과 프로필

- [x] 3.1 Supabase client와 Repository protocol 및 production/test 구현을 구성한다
- [x] 3.2 익명 로그인과 닉네임 2~20자 검증을 구현한다
- [x] 3.3 Keychain 기반 세션 복원·갱신·무효 세션 정리를 구현한다
- [x] 3.4 profile 조회·생성·닉네임 변경을 구현한다
- [x] 3.5 PhotosUI 기반 아바타 선택·업로드·교체·삭제를 구현한다
- [x] 3.6 로그아웃과 사용자별 local data 정리를 구현한다
- [x] 3.7 인증·프로필 성공, 거부, 네트워크 재시도 unit test를 작성한다

## 4. 채팅 데이터와 화면

- [ ] 4.1 기존 Supabase message/profile/attachment 응답을 Swift DTO와 domain model로 매핑한다
- [ ] 4.2 공용 채팅방 참여와 접근 오류 처리를 구현한다
- [ ] 4.3 최신 메시지 50개 조회와 `(created_at, id)` cursor를 구현한다
- [ ] 4.4 상단 도달 시 이전 페이지 단일 요청과 scroll anchor 보존을 구현한다
- [ ] 4.5 client message ID 기반 텍스트 전송·낙관적 상태·재시도를 구현한다
- [ ] 4.6 message ID 및 client message ID 기반 중복 병합을 구현한다
- [ ] 4.7 Supabase Realtime 구독과 앱 생명주기별 연결 관리를 구현한다
- [ ] 4.8 재연결 후 마지막 cursor 이후 누락 메시지 보완을 구현한다
- [ ] 4.9 텍스트·이미지 답장 선택, 취소, 인용 표시와 원문 이동을 구현한다
- [ ] 4.10 텍스트 전체·부분 복사와 네이티브 context menu를 구현한다
- [ ] 4.11 읽음 위치 저장, 새 메시지 구분선과 초기 scroll focus를 구현한다
- [ ] 4.12 과거 대화 중 새 메시지 수신과 최신 메시지 이동 동작을 구현한다
- [ ] 4.13 과거 위치에서 전송하면 최신 메시지 위치로 이동하게 구현한다
- [ ] 4.14 Dynamic Type, VoiceOver, Reduce Motion과 키보드/Safe Area 동작을 검증한다
- [ ] 4.15 pagination, 중복 병합, 재연결, 읽음과 답장 unit test를 작성한다

## 5. 이미지 메시지와 캐시

- [ ] 5.1 PhotosUI 단일 이미지 선택과 JPEG/PNG/WebP, decode, 10MB 검증을 구현한다
- [ ] 5.2 이미지 pixel 크기 추출과 업로드 전 미리보기를 구현한다
- [ ] 5.3 private Storage upload와 `create_image_message` RPC 확정을 구현한다
- [ ] 5.4 업로드 진행·실패·동일 client message ID 재시도와 고아 객체 정리를 구현한다
- [ ] 5.5 attachment 크기 기반 placeholder와 signed URL 갱신을 구현한다
- [ ] 5.6 attachment ID 또는 Storage path 기반 사용자별 disk cache를 구현한다
- [ ] 5.7 화면 크기별 downsampling, memory LRU와 동일 요청 coalescing을 구현한다
- [ ] 5.8 cache byte/항목 한도, LRU eviction, 손상 항목 복구를 구현한다
- [ ] 5.9 로그아웃 시 현재 사용자의 private image cache 삭제를 구현한다
- [ ] 5.10 이미지 상세보기의 확대·축소·이동을 구현한다
- [ ] 5.11 PhotoKit 사진 추가 권한과 원본 이미지 저장·오류 안내를 구현한다
- [ ] 5.12 스크롤 아웃 후 재진입 첫 프레임과 재다운로드 여부를 계측하는 test를 작성한다
- [ ] 5.13 image upload, cache 격리, eviction과 복구 test를 작성한다

## 6. iOS 푸시와 배지

- [ ] 6.1 현재 `push_subscriptions`가 iOS platform과 설치 식별자를 지원하는지 검증한다
- [ ] 6.2 필요한 경우 backward-compatible migration, RLS 및 down migration을 작성한다
- [ ] 6.3 APNs entitlement, Background Modes와 Firebase iOS client 설정을 구성한다
- [ ] 6.4 사용자 동의 후 알림 권한 요청과 시스템 설정 안내를 구현한다
- [ ] 6.5 APNs 등록과 FCM token 발급·갱신·설치별 upsert를 구현한다
- [ ] 6.6 로그아웃·알림 비활성화 시 token 정리와 배지 제거를 구현한다
- [ ] 6.7 foreground 현재 방 중복 알림 억제와 in-app 처리를 구현한다
- [ ] 6.8 background·종료 상태 알림 payload와 표시를 검증한다
- [ ] 6.9 cold/warm launch 알림 선택의 세션 복원과 채팅방 routing을 구현한다
- [ ] 6.10 unread 수 기반 앱 배지 갱신·읽음 후 제거를 구현한다
- [ ] 6.11 token RLS와 client bundle 내 서버 자격증명 부재를 검증한다

## 7. 자동화 검증과 웹 회귀

- [ ] 7.1 Swift format/lint 또는 compiler warning 기준을 CI에 고정한다
- [ ] 7.2 DTO fixture와 기존 RPC 응답 contract test를 작성한다
- [ ] 7.3 인증, 채팅, 이미지와 알림 상태 모델 unit test 전체를 실행한다
- [ ] 7.4 네트워크 단절·복구와 background/foreground 전환 test를 실행한다
- [ ] 7.5 긴 대화의 pagination, memory와 image cache 성능을 점검한다
- [x] 7.6 기존 Flutter analyze/test/web build를 실행한다
- [ ] 7.7 Chrome에서 로그인, 텍스트·이미지 채팅과 기존 푸시 회귀를 확인한다

## 8. macOS CI와 서명 준비

- [x] 8.1 iOS 경로 변경 시 실행되는 macOS unsigned build/test workflow를 추가한다
- [ ] 8.2 CI의 Xcode, Swift와 dependency 버전을 고정하고 cache 전략을 구성한다
- [ ] 8.3 Apple Developer App ID와 App Store Connect app record 준비 절차를 문서화한다
- [ ] 8.4 인증서, provisioning profile, App Store Connect API key와 APNs key 등록 절차를 문서화한다
- [ ] 8.5 보호된 secret에서 signing material을 임시 keychain으로 주입하는 job을 구현한다
- [ ] 8.6 release archive/export job과 artifact 보관을 구현한다
- [x] 8.7 iOS workflow가 Web workflow를 실행하거나 배포하지 않는지 검증한다

## 9. 구현 결과 보고와 Git 승인

- [x] 9.1 구현 파일, migration, 테스트와 미해결 위험을 사용자에게 보고한다
- [x] 9.2 commit 및 원격 push에 대한 별도 명시적 승인을 받는다
- [x] 9.3 승인된 범위만 commit하고 원격 branch에 push한다
- [x] 9.4 원격 macOS CI build/test 결과와 signed archive 상태를 보고한다

## 10. TestFlight 승인과 실기기 검증

- [ ] 10.1 TestFlight build 번호, release note와 tester 범위를 준비한다
- [ ] 10.2 App Store Connect 업로드에 대한 별도 명시적 배포 승인을 받는다
- [ ] 10.3 승인 후에만 보호된 workflow로 내부 TestFlight build를 업로드한다
- [ ] 10.4 build 처리 상태와 설치 가능 여부를 확인한다
- [ ] 10.5 실기기에서 세션 복원, 텍스트·답장·읽음·pagination을 검증한다
- [ ] 10.6 실기기에서 이미지 업로드·캐시 재표시·확대·저장을 검증한다
- [ ] 10.7 foreground, background와 종료 상태 푸시·배지·알림 routing을 검증한다
- [ ] 10.8 네트워크 단절·재연결과 앱 생명주기 복구를 검증한다
- [ ] 10.9 발견 이슈, 우회책과 후속 변경 필요성을 보고한다
