## Why

MangoTalk의 기존 Flutter Web 앱을 보존하면서도 WebView나 Flutter 엔진에 의존하지 않는 순수 iOS 경험이 필요하다. Swift와 SwiftUI로 별도 iOS 클라이언트를 구축해 현재 Supabase 기반 채팅 기능을 재사용하고, iOS 알림·사진·백그라운드 동작과 TestFlight 배포를 플랫폼 표준 방식으로 제공한다.

## What Changes

- 기존 Flutter Web 소스와 GitHub Pages 배포 흐름을 변경하지 않고 별도의 Swift/SwiftUI Xcode 프로젝트를 추가한다.
- Supabase Auth, Database, Realtime, Storage 및 기존 RPC 계약을 사용하는 iOS 데이터 계층을 구현한다.
- 익명 로그인, 프로필, 최신 메시지 50개 조회, 과거 메시지 페이지네이션, 실시간 수신, 답장, 읽음 위치와 최신 메시지 이동을 iOS에 구현한다.
- PhotosUI와 PhotoKit을 이용한 이미지 선택·업로드·확대·저장 기능 및 사용자별 제한된 메모리/디스크 이미지 캐시를 구현한다.
- APNs와 Firebase Cloud Messaging을 연결해 포그라운드·백그라운드·종료 상태 알림, 토큰 수명주기, 배지 및 알림 선택 라우팅을 구현한다.
- macOS CI에서 서명된 iOS 아카이브를 생성하고, 명시적 배포 승인 후에만 TestFlight로 업로드하는 별도 워크플로를 추가한다.
- 웹 익명 세션은 iOS로 자동 이전하지 않는다. 계정 연동은 별도 변경으로 다루며, 이번 범위에서는 각 설치의 익명 세션을 독립적으로 유지한다.
- 코드·설정 변경, 커밋·push 및 TestFlight 배포를 서로 분리된 승인 단계로 운영한다.

## Capabilities

### New Capabilities

- `native-ios-foundation`: SwiftUI 앱 구조, iOS용 Supabase 설정, 익명 세션·프로필, 보안 설정과 기존 웹앱 격리를 정의한다.
- `native-ios-chat`: 기존 백엔드 계약을 사용하는 메시지 조회·페이지네이션·전송·답장·읽음·실시간 재연결 동작을 정의한다.
- `native-ios-media`: iOS 사진 선택, 이미지 메시지 업로드·표시·저장, 안정적 레이아웃과 제한된 private 이미지 캐시를 정의한다.
- `native-ios-notifications`: APNs/FCM 권한, 설치 토큰, 앱 상태별 알림, 배지 및 알림 선택 라우팅을 정의한다.
- `native-ios-delivery`: macOS CI 빌드·서명·검증과 승인 기반 TestFlight 배포를 정의한다.

### Modified Capabilities

- 없음. 기존 Flutter Web 기능 요구사항과 배포 흐름은 그대로 유지한다.

## Impact

- 새 코드: 기존 저장소 내 독립적인 Swift/SwiftUI Xcode 프로젝트와 테스트 타깃
- 기존 코드: Flutter/Dart 앱과 `web/`은 기능 회귀 확인 외에는 변경하지 않음
- 백엔드: 기존 Supabase 테이블, RPC, RLS, Realtime 및 Storage 버킷 재사용; iOS push subscription 지원에 필요한 최소 스키마 변경 가능
- 외부 서비스: Apple Developer, App Store Connect, APNs, Firebase iOS 앱 설정 및 macOS CI 필요
- 비밀정보: App Store Connect API 키, 서명 인증서, provisioning profile 및 서버 자격증명은 저장소에 커밋하지 않고 CI secret으로만 관리
- 사용자 데이터: 웹과 iOS의 익명 인증 사용자는 자동으로 동일 계정이 되지 않음
- 운영: 기존 웹 배포와 iOS TestFlight 배포를 독립 워크플로와 독립 승인 게이트로 운영
