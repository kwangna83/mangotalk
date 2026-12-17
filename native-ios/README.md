# MangoTalk Native iOS

This directory contains the native Swift and SwiftUI MangoTalk client. It does not embed the Flutter runtime or a `WKWebView`.

## Requirements

- macOS 26 or later
- Xcode 26.2
- XcodeGen 2.49.1
- iOS 17 or later deployment target

The project pins Supabase Swift 2.55.8 and Firebase Apple SDK 13.3.0 through Swift Package Manager.

The iOS app target uses bundle ID `com.mango.mangoTalk`. Supabase Auth stores its
installation-specific anonymous session in the iOS Keychain; it does not import the
Flutter Web anonymous session.

## Generate the Xcode project

```sh
cd native-ios
xcodegen generate --spec project.yml
open MangoTalk.xcodeproj
```

`MangoTalk.xcodeproj` is generated and intentionally not committed. `project.yml` is the source of truth.

## Local configuration

Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig`, then replace the example Supabase values. The local file is ignored by Git.

Firebase will remain disabled until `MangoTalk/Resources/GoogleService-Info.plist` is provided. That environment-specific file is also ignored by Git.

Never place a Supabase service-role key, Firebase service-account key, Apple `.p8`, certificate, or provisioning profile in this directory.

## Unsigned verification

```sh
xcodebuild \
  -project MangoTalk.xcodeproj \
  -scheme MangoTalk \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.2' \
  CODE_SIGNING_ALLOWED=NO \
  test
```
