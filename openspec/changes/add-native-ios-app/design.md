## Context

MangoTalk은 현재 Flutter Web 클라이언트와 Supabase 기반 백엔드로 운영된다. 인증은 익명 세션과 `profiles` 테이블을 사용하고, 채팅은 PostgreSQL/RPC/Realtime, 이미지는 private Storage와 signed URL, 푸시는 Firebase를 사용한다. 기존 저장소에는 Flutter가 생성한 `ios/` 디렉터리가 있지만 이는 순수 Swift 앱이 아니므로 재사용하거나 대체하지 않는다.

새 iOS 앱은 WebView와 Flutter 엔진 없이 Swift와 SwiftUI로 구현하며 기존 웹앱과 동시에 운영한다. Windows 개발 환경에서는 iOS 바이너리를 만들 수 없으므로 코드 검토와 일부 정적 검증은 Windows에서 수행하고 실제 빌드·서명·테스트는 macOS CI와 실기기 TestFlight에서 수행한다.

## Goals / Non-Goals

**Goals:**

- 기존 Flutter Web 앱을 그대로 유지하면서 독립적인 SwiftUI iOS 앱을 추가한다.
- 현재 Supabase 데이터·RPC·RLS·Realtime·Storage 계약을 최대한 재사용한다.
- 현재 채팅, 이미지, 읽음, 답장, 최신 위치 이동과 푸시 경험을 iOS 네이티브 방식으로 제공한다.
- 이미지 재표시 시 불필요한 다운로드와 로딩 깜빡임을 줄이는 제한된 private 디스크 캐시를 제공한다.
- macOS CI에서 반복 가능한 빌드·서명·TestFlight 배포를 제공한다.
- 구현, Git 원격 반영, TestFlight 배포를 각각 별도의 사용자 승인 단계로 분리한다.

**Non-Goals:**

- 기존 Flutter Web 앱을 Swift로 변환하거나 제거하지 않는다.
- WebView로 기존 웹사이트를 감싸지 않는다.
- Flutter의 `ios/` Runner를 순수 Swift 앱으로 개조하지 않는다.
- 이번 변경에서 Android 앱을 구현하지 않는다.
- 웹 익명 계정과 iOS 익명 계정을 자동 병합하지 않는다.
- 이번 변경에서 공개 App Store 출시까지 자동화하지 않는다. 최초 목표는 내부 TestFlight다.

## Decisions

### 1. 독립적인 `native-ios` 프로젝트

저장소 루트에 `native-ios/`를 추가하고 자체 Xcode project, 앱 target, unit test target 및 UI test target을 둔다. 기존 Flutter `lib/`, `web/`, `ios/`와 웹 배포 workflow는 유지한다.

별도 저장소도 고려했지만, 초기에는 백엔드 계약과 OpenSpec을 함께 검토하고 웹 회귀를 한 변경 집합에서 확인할 수 있도록 monorepo를 선택한다. 프로젝트 규모나 접근 권한이 달라지면 이후 분리할 수 있다.

### 2. SwiftUI 기능 단위 구조

앱은 `App`, `Core`, `Features/Auth`, `Features/Profile`, `Features/Chat`, `Features/Media`, `Features/Notifications`로 나눈다. View는 사용자 상호작용과 렌더링을 담당하고, 상태 모델은 Swift Concurrency로 비동기 작업을 조정하며, Repository가 Supabase/Firebase SDK를 감싼다.

UI와 SDK 호출을 직접 결합하는 방식은 초기 코드는 짧지만 재연결, 중복 메시지 병합, 테스트와 실패 복구가 어려우므로 사용하지 않는다.

### 3. 기존 Supabase 계약 재사용

iOS 앱은 `profiles`, `room_members`, `messages`, `message_attachments`, `message_read_positions`, `push_subscriptions` 및 기존 Storage bucket을 사용한다. 메시지 조회·읽음·이미지 생성은 현재 RPC 이름과 cursor 규칙을 유지한다. 스키마 변경은 iOS 설치 토큰 표현처럼 기존 계약으로 지원할 수 없는 최소 범위에만 허용하며 별도 마이그레이션과 rollback을 작성한다.

서비스 역할 키와 Firebase 서버 자격증명은 앱에 포함하지 않는다. iOS 앱에는 공개 가능한 Supabase URL/publishable key와 Firebase client configuration만 주입하고, 데이터 접근은 RLS와 인증 세션으로 제한한다.

### 4. 설치별 익명 사용자 유지

Supabase 익명 세션은 Keychain을 통해 iOS 설치에서 복원한다. 웹의 익명 세션을 iOS로 복사하지 않으며 같은 닉네임도 같은 사용자로 간주하지 않는다. 웹·iOS 간 동일 사용자 경험이 필요해지면 Sign in with Apple 또는 명시적 계정 연결을 별도 변경으로 설계한다.

### 5. 커서 기반 채팅 상태

최초 진입 시 최신 50개만 가져오고 `(created_at, id)` cursor로 이전 페이지를 요청한다. 목록 상단에 이전 메시지를 삽입할 때 현재 보이는 anchor의 위치를 유지한다. 새 메시지는 ID와 `client_message_id`로 병합하고, 재연결 후 마지막 메시지 이후를 조회해 누락을 보완한다. 과거 위치에서 사용자가 메시지를 전송하면 최신 위치로 이동한다.

SwiftUI의 단순 배열 index를 항목 identity로 사용하면 이전 페이지 삽입과 실시간 갱신 시 잘못된 재사용이 발생할 수 있으므로 서버 message ID를 안정적인 identity로 사용한다.

### 6. 안정적 이미지 파이프라인

이미지는 attachment ID 또는 Storage path를 캐시 키로 사용하고 signed URL 문자열은 키로 사용하지 않는다. 목록용 이미지는 화면 크기에 맞게 downsample하여 제한된 memory LRU에 두고, 원본 byte는 사용자별 디스크 cache에 둔다. 동일 키의 동시 요청은 하나로 합치며, 손상·누락·만료 시 새 signed URL을 받아 복구한다.

캐시는 사용자 ID별 namespace로 격리하고 로그아웃 시 해당 namespace를 삭제한다. 항목 수와 총 byte 한도를 두고 오래 사용하지 않은 항목부터 정리한다. 이미지 크기 메타데이터가 있으면 다운로드 전에 종횡비를 예약해 목록 점프와 깜빡임을 줄인다.

### 7. APNs와 FCM 역할 분리

iOS 권한과 앱 상태 처리는 `UNUserNotificationCenter`와 UIApplication delegate adapter가 담당하고, 설치 토큰 및 서버 발송 호환성은 Firebase Messaging을 사용한다. 토큰 행은 `platform = ios`와 설치 식별자로 upsert한다. 포그라운드에서 현재 채팅방을 보고 있으면 중복 시스템 알림을 억제하고 Realtime UI로 표시한다.

알림 payload에는 화면 이동에 필요한 식별자만 포함하고 민감한 전체 메시지나 자격증명은 포함하지 않는다. 알림 선택 시 세션을 먼저 복원한 뒤 권한이 있는 채팅방으로 이동한다.

### 8. 독립적인 macOS CI와 secret 관리

웹 workflow와 별도로 수동 실행 가능한 iOS workflow를 둔다. 초기 단계는 unsigned build와 test만 수행하고, 서명 자료와 App Store Connect API key가 준비된 후 archive/export/upload 단계를 활성화한다. 인증서, provisioning profile, `.p8`, 비밀번호 및 서버 secret은 GitHub Secrets에만 저장한다.

자동 push 배포는 사용하지 않는다. TestFlight upload job은 수동 입력 또는 보호된 environment 승인 뒤에만 실행한다.

### 9. 단계별 승인 게이트

문서 승인 후에만 애플리케이션 소스를 수정한다. 구현과 로컬/CI 검증 결과를 보고한 뒤 별도 승인을 받아 commit과 push를 수행한다. 원격 CI에서 검증된 archive가 준비되어도 TestFlight 업로드는 다시 명시적 승인을 받은 뒤 수행한다.

### 10. 초기 네이티브 도구 기준

최소 배포 대상은 iOS 17, 최종 bundle ID는 `com.mango.mangoTalk`으로 사용한다. Xcode 26.2와 Swift 6을 기준으로 XcodeGen 2.49.1에서 프로젝트를 생성하고, Supabase Swift 2.55.8과 Firebase Apple SDK 13.3.0을 exact version으로 고정한다. Apple Developer Team과 실제 지원 기기 범위는 서명 archive 전에 확정한다.

첫 내부 TestFlight는 기존 운영 Supabase를 사용하며 익명 로그인·세션 복원, 프로필, 텍스트 채팅, 최신 50개와 과거 메시지 조회, Realtime 수신, 이미지 업로드·캐시, background·종료 상태 알림을 포함한다. 운영 데이터와 함께 검증하므로 전용 테스트 닉네임을 사용하고, 스키마 변경은 기존 웹과 호환되는 rollback 가능한 변경으로 제한한다.

### 기능 이전 기준

| 기능 | 기존 웹 | Swift iOS 목표 | 백엔드 변경 예상 |
|---|---|---|---|
| 익명 로그인·세션 복원 | 지원 | Keychain 기반 지원 | 없음 |
| 프로필·아바타 | 지원 | PhotosUI 기반 지원 | 없음 |
| 최근 50개·과거 페이지 | 지원 | 동일 cursor 동작 | 없음 |
| 텍스트·답장·복사 | 지원 | 네이티브 메뉴 포함 | 없음 |
| Realtime·재연결 보완 | 지원 | 앱 생명주기 포함 | 없음 |
| 읽음 위치·새 메시지 구분 | 지원 | 동일 동작 | 없음 |
| 이미지 업로드·표시 | 지원 | PhotosUI/SwiftUI 구현 | 없음 |
| 이미지 재표시 캐시 | Web cache | 사용자별 iOS 디스크 cache | 없음 |
| 이미지 저장 | 공유/다운로드 | PhotoKit 저장 | 없음 |
| 푸시·배지·알림 이동 | Web FCM | APNs+FCM 네이티브 | 토큰 필드 검증 필요 |
| 배포 | GitHub Pages | macOS CI/TestFlight | 없음 |

## Risks / Trade-offs

- [Flutter UI와 상태 로직을 재사용할 수 없어 개발량이 큼] → 백엔드 계약과 기능별 acceptance scenario를 기준으로 작은 milestone로 구현한다.
- [웹과 iOS 익명 사용자가 서로 다른 계정이 됨] → 첫 화면과 테스트 안내에 설치별 세션 특성을 명확히 하고, 계정 연동은 별도 변경으로 분리한다.
- [Windows에서 Xcode 오류를 즉시 재현할 수 없음] → 작은 단위로 push하기 전 정적 검토를 수행하고 macOS CI의 unsigned build를 초기부터 구성한다.
- [Swift SDK와 기존 RPC의 JSON 타입 차이] → DTO와 contract test fixture를 두고 시간대, UUID, nullable attachment 및 중첩 profile 응답을 검증한다.
- [긴 채팅의 메모리와 이미지 디스크 사용량 증가] → 최근 50개 페이지, downsampling, bounded LRU와 디스크 quota를 적용한다.
- [APNs/FCM 설정 누락은 빌드는 성공해도 알림 실패로 이어짐] → entitlement, provisioning, Firebase registration과 실제 종료 상태 수신을 TestFlight acceptance 항목으로 둔다.
- [새 iOS 변경이 공용 Supabase 데이터에 영향을 줄 수 있음] → 가능하면 별도 TestFlight 환경을 사용하고, production을 사용할 경우 전용 테스트 사용자와 rollback 가능한 마이그레이션만 적용한다.
- [한 저장소의 두 클라이언트가 배포 실수를 유발할 수 있음] → 경로 필터와 독립 workflow, 명확한 artifact 이름 및 별도 승인 environment를 사용한다.

## Migration Plan

1. 이 변경 문서와 iOS 최소 지원 버전, backend 환경, bundle ID를 승인한다.
2. `native-ios/` 프로젝트와 unit/UI test target을 추가하고 macOS unsigned build를 통과시킨다.
3. 인증·프로필과 텍스트 채팅 vertical slice를 구현해 backend contract를 검증한다.
4. 페이지네이션, Realtime 복구, 답장, 읽음 위치와 최신 위치 이동을 구현한다.
5. 이미지 선택·업로드·캐시·상세보기·저장을 구현한다.
6. 필요 시 push subscription migration을 먼저 적용한 뒤 APNs/FCM과 배지를 구현한다.
7. 기존 Web build/test와 Chrome smoke test를 수행해 회귀가 없음을 확인한다.
8. 변경·검증 결과 보고 후 승인받아 commit/push한다.
9. Apple signing과 App Store Connect secret을 보호된 CI 환경에 등록하고 signed archive를 검증한다.
10. 별도 배포 승인을 받은 뒤 내부 TestFlight에 업로드하고 실기기 acceptance test를 수행한다.

Rollback은 기존 웹 배포에 영향을 주지 않고 TestFlight build 배포를 중단하는 방식으로 수행한다. 백엔드 migration이 포함되면 iOS 전용 필드/정책만 되돌리는 down migration을 준비하며, 기존 웹에서 사용하는 컬럼이나 정책을 제거하지 않는다.

## Open Questions

- Apple Developer Team ID와 iOS 17 이상에서 검증할 실제 기기 범위
- 향후 웹과 iOS 사용자 계정 연동을 위해 Sign in with Apple을 도입할지 여부
