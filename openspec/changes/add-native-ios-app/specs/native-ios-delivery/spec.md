## ADDED Requirements

### Requirement: macOS 기반 iOS 빌드
시스템은 고정된 도구 버전을 사용하는 macOS CI에서 Swift iOS 앱을 build하고 unit test와 UI-independent test를 MUST 실행해야 한다.

#### Scenario: iOS pull request 검증
- **WHEN** iOS 프로젝트 또는 공유 backend contract 관련 파일이 변경된다
- **THEN** CI는 macOS에서 dependency를 복원하고 앱 build와 자동화 test를 수행한다

### Requirement: 웹과 iOS 배포 분리
시스템은 iOS build·archive·upload workflow가 기존 Web workflow를 실행하거나 Web 배포 상태를 변경하지 않도록 MUST 분리해야 한다.

#### Scenario: iOS archive 생성
- **WHEN** 운영자가 iOS workflow를 수동 실행한다
- **THEN** 시스템은 iOS artifact만 생성하고 GitHub Pages를 배포하지 않는다

### Requirement: 안전한 서명과 설정 주입
시스템은 iOS signing material, App Store Connect API key와 환경 설정을 보호된 CI secret에서 주입하고 저장소 또는 build log에 MUST 노출하지 않아야 한다.

#### Scenario: 서명된 archive 생성
- **WHEN** 보호된 workflow가 올바른 인증서와 provisioning profile로 실행된다
- **THEN** 시스템은 지정된 bundle ID와 team으로 서명된 archive 또는 IPA를 생성한다

#### Scenario: 필수 secret 누락
- **WHEN** 서명 또는 업로드에 필요한 secret이 없다
- **THEN** workflow는 업로드 전에 실패하고 secret 값을 log에 출력하지 않는다

### Requirement: 분리된 승인 게이트
프로젝트 작업자는 문서 승인 후에만 앱 소스를 변경하고, 검증 후 commit·push 승인과 TestFlight 배포 승인을 각각 별도로 MUST 받아야 한다.

#### Scenario: 문서만 승인됨
- **WHEN** 사용자가 제안서와 설계를 승인했지만 구현을 승인하지 않았다
- **THEN** 작업자는 Swift 애플리케이션 소스를 변경하지 않는다

#### Scenario: 구현과 검증 완료
- **WHEN** 승인된 구현과 로컬 또는 CI 검증이 완료된다
- **THEN** 작업자는 결과를 보고하고 별도 승인이 있을 때까지 commit과 push를 수행하지 않는다

#### Scenario: archive 준비 완료
- **WHEN** 서명된 TestFlight용 archive가 검증되었지만 배포 승인이 없다
- **THEN** 시스템은 App Store Connect에 build를 업로드하지 않는다

### Requirement: 내부 TestFlight 검증
시스템은 배포 승인 후 내부 TestFlight build를 업로드하고 핵심 기능의 실기기 acceptance 결과를 MUST 기록해야 한다.

#### Scenario: 내부 TestFlight 배포
- **WHEN** 사용자가 검증 결과를 확인하고 TestFlight 업로드를 명시적으로 승인한다
- **THEN** 보호된 workflow는 build를 App Store Connect에 업로드하고 build 식별자와 결과를 보고한다

#### Scenario: 실기기 acceptance
- **WHEN** 내부 TestFlight build가 처리되어 설치 가능하다
- **THEN** 테스터는 세션 복원, 채팅, 이미지, 네트워크 복구, background·종료 푸시와 알림 라우팅 결과를 확인한다

### Requirement: iOS 중단과 웹 지속
시스템은 iOS 배포를 중단하거나 TestFlight build를 교체하더라도 기존 웹 서비스를 계속 MUST 제공해야 한다.

#### Scenario: iOS build 문제 발견
- **WHEN** TestFlight에서 중대한 iOS 문제가 발견된다
- **THEN** 운영자는 해당 build의 테스트 배포를 중단하고 웹앱과 웹 배포는 그대로 유지한다
