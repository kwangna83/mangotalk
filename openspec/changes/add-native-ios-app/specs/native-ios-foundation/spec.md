## ADDED Requirements

### Requirement: 순수 Swift iOS 클라이언트
시스템은 WebView와 Flutter 엔진을 사용하지 않는 Swift 및 SwiftUI 기반의 독립적인 iOS 애플리케이션을 MUST 제공해야 한다.

#### Scenario: iOS 앱 실행
- **WHEN** 사용자가 설치된 MangoTalk iOS 앱을 실행한다
- **THEN** 시스템은 웹 페이지를 로드하지 않고 SwiftUI 화면과 iOS 네이티브 생명주기로 앱을 표시한다

### Requirement: 기존 웹앱 격리
시스템은 iOS 프로젝트와 빌드·배포 경로를 기존 Flutter Web 프로젝트와 분리하고 기존 웹 소스와 배포 동작을 MUST 유지해야 한다.

#### Scenario: iOS 코드 변경
- **WHEN** iOS 기능만 수정하거나 iOS build workflow를 실행한다
- **THEN** 기존 Flutter Web 산출물과 GitHub Pages 배포 상태는 변경되지 않는다

#### Scenario: 웹앱 회귀 검증
- **WHEN** iOS 변경의 통합 검증을 수행한다
- **THEN** 시스템은 기존 Web build와 핵심 Chrome smoke test가 계속 통과함을 확인한다

### Requirement: iOS Supabase 환경 설정
시스템은 iOS 앱이 환경별 Supabase 공개 설정을 사용하되 service-role key와 서버 자격증명을 앱 bundle에 포함하지 않도록 MUST 해야 한다.

#### Scenario: 릴리스 앱 bundle 검사
- **WHEN** 생성된 iOS archive의 설정과 문자열을 검사한다
- **THEN** Supabase URL과 publishable client key 외에 service-role key 또는 Firebase 서버 private key가 존재하지 않는다

### Requirement: 익명 세션과 프로필
시스템은 유효한 닉네임으로 Supabase 익명 세션과 프로필을 생성하고 앱 재실행 시 iOS 보안 저장소의 세션을 MUST 복원해야 한다.

#### Scenario: 최초 시작
- **WHEN** 인증되지 않은 사용자가 앞뒤 공백을 제외한 2자 이상 20자 이하 닉네임을 제출한다
- **THEN** 시스템은 익명 사용자와 프로필을 생성하고 공용 채팅 화면으로 이동한다

#### Scenario: 앱 재실행
- **WHEN** 유효한 iOS 익명 세션이 저장된 사용자가 앱을 다시 실행한다
- **THEN** 시스템은 새 사용자를 생성하지 않고 기존 세션과 프로필을 복원한다

#### Scenario: 웹 익명 사용자 존재
- **WHEN** 같은 사람이 웹에서 익명 세션을 사용한 뒤 iOS 앱을 처음 실행한다
- **THEN** 시스템은 웹 세션을 자동 복사하거나 동일 사용자로 추정하지 않고 별도의 iOS 익명 세션을 생성한다

### Requirement: 프로필 관리
시스템은 인증 사용자가 자신의 닉네임과 아바타를 조회·변경·삭제할 수 있게 하고 다른 사용자의 프로필 변경은 RLS로 MUST 차단해야 한다.

#### Scenario: 프로필 변경
- **WHEN** 인증 사용자가 유효한 닉네임과 지원되는 아바타 이미지를 저장한다
- **THEN** 시스템은 자신의 프로필과 Storage 객체를 갱신하고 최신 프로필을 앱에 표시한다

#### Scenario: 다른 사용자 프로필 변경
- **WHEN** 인증 사용자가 다른 사용자 ID의 프로필을 변경하려 한다
- **THEN** 데이터베이스는 요청을 거부한다

### Requirement: 앱 생명주기와 네트워크 복구
시스템은 iOS 앱이 active, inactive, background 상태를 오갈 때 세션과 진행 중 상태를 안전하게 유지하고 네트워크 복구 후 필요한 동기화를 MUST 재개해야 한다.

#### Scenario: 백그라운드 후 복귀
- **WHEN** 사용자가 앱을 백그라운드로 보냈다가 다시 활성화한다
- **THEN** 시스템은 세션을 검증하고 현재 채팅의 Realtime 연결과 누락 메시지 동기화를 복구한다
