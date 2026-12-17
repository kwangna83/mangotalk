## ADDED Requirements

### Requirement: iOS 알림 동의와 등록
시스템은 사용자의 명시적 선택 후에만 iOS 알림 권한을 요청하고 허용된 설치의 APNs/FCM 토큰을 인증 사용자에게 MUST 연결해야 한다.

#### Scenario: 알림 허용
- **WHEN** 인증 사용자가 알림 받기를 선택하고 iOS 권한을 허용한다
- **THEN** 시스템은 현재 설치의 토큰을 `platform = ios`로 등록하고 활성 상태를 표시한다

#### Scenario: 알림 거부
- **WHEN** 사용자가 iOS 알림 권한을 거부한다
- **THEN** 시스템은 채팅 사용을 허용하고 시스템 설정에서 권한을 변경하는 방법을 안내한다

### Requirement: iOS 토큰 수명주기
시스템은 설치 식별자별 토큰 갱신, 로그아웃과 만료 토큰 비활성화를 중복 행 없이 MUST 처리해야 한다.

#### Scenario: FCM 토큰 갱신
- **WHEN** Firebase가 현재 iOS 설치에 새 토큰을 발급한다
- **THEN** 시스템은 같은 설치의 기존 토큰을 교체한다

#### Scenario: 로그아웃
- **WHEN** 사용자가 현재 iOS 설치에서 로그아웃한다
- **THEN** 시스템은 해당 설치 토큰이 이전 사용자에게 발송되지 않도록 제거하거나 비활성화하고 앱 배지를 지운다

### Requirement: 앱 상태별 알림
시스템은 앱의 foreground, background와 종료 상태에 맞게 새 메시지를 알리고 현재 채팅방의 중복 알림을 MUST 억제해야 한다.

#### Scenario: 백그라운드 또는 종료 상태
- **WHEN** 알림이 허용된 앱이 background 또는 종료 상태에서 다른 사용자의 새 메시지를 수신한다
- **THEN** iOS는 발신자와 안전하게 제한된 미리보기를 포함한 시스템 알림을 표시한다

#### Scenario: 대상 채팅방을 보고 있음
- **WHEN** 사용자가 foreground에서 알림 대상 채팅방을 보고 있다
- **THEN** 시스템은 중복 시스템 알림 대신 Realtime 채팅 UI로 메시지를 표시한다

### Requirement: 알림 선택 라우팅
시스템은 사용자가 알림을 선택하면 세션을 복원한 뒤 payload의 채팅방으로 MUST 이동해야 한다.

#### Scenario: 유효한 세션으로 선택
- **WHEN** 유효한 세션의 사용자가 메시지 알림을 선택한다
- **THEN** 앱은 대상 채팅방을 열고 관련 메시지 내역을 표시한다

#### Scenario: 복원할 세션 없음
- **WHEN** 세션이 없거나 유효하지 않은 상태에서 알림을 선택한다
- **THEN** 앱은 인증 흐름을 먼저 표시하고 권한 확인 후에만 대상 방으로 이동한다

### Requirement: 네이티브 앱 배지
시스템은 iOS 앱 아이콘에 안 읽은 메시지 수를 표시하고 메시지 읽음, 로그아웃 또는 알림 비활성화 시 배지를 MUST 갱신하거나 제거해야 한다.

#### Scenario: 백그라운드 새 메시지
- **WHEN** iOS 설치가 수신자별 안 읽은 수가 포함된 새 메시지 알림을 받는다
- **THEN** 시스템은 앱 아이콘 배지를 해당 수로 설정한다

#### Scenario: 최신 메시지 읽음
- **WHEN** 사용자가 대상 채팅방의 최신 메시지를 읽음 처리한다
- **THEN** 시스템은 서버 상태와 일치하도록 배지를 갱신하거나 제거한다

### Requirement: 알림 자격증명 보안
시스템은 APNs signing key, Firebase 서버 private key와 Supabase service-role key를 iOS 앱 bundle에 포함하지 않고 다른 사용자의 토큰 접근을 RLS로 MUST 거부해야 한다.

#### Scenario: 다른 사용자 토큰 접근
- **WHEN** 인증 사용자가 다른 사용자의 push subscription을 조회하거나 변경하려 한다
- **THEN** 데이터베이스는 요청을 거부한다
