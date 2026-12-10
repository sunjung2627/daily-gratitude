# 하루 감사
아이폰 iOS 17 이상용 SwiftUI / WidgetKit 소스 프로젝트. 설치 파일이 아닙니다.

## 빌드
macOS에서 Xcode 및 XcodeGen 설치 후 `xcodegen generate` 실행, Gratitude.xcodeproj 열기. 두 타깃에 동일한 Apple Developer 팀 지정. 고유한 Bundle ID와 App Group을 등록하고 두 entitlements 및 Shared/Store.swift의 그룹 ID를 일치시키기. App Groups 지원 서명 프로파일 필요. 기기에 빌드하거나 유료 개발자 계정으로 TestFlight 배포.

## 사용
설치 후 앱을 한 번 열고 잠금화면 길게 누르기 → 사용자화 → 잠금화면 → 시계 아래 위젯 → 하루 감사 추가. 하트로 증가, 앱에서 기록 확인.

## 검증 상태
macOS/Xcode 및 실제 iPhone이 없는 환경에서 작성한 소스입니다. 빌드, 서명, 실제 잠금 상태에서의 버튼 실행 및 갱신, 동시 입력 저장, 자정 갱신은 검증되지 않았습니다. 잠금화면 색상과 갱신 시점은 iOS가 관리합니다. App Groups는 무료 Personal Team에서 지원되지 않을 수 있으므로 유료 계정이 필요할 수 있습니다. 기록은 기기 내 공유 UserDefaults에 저장되며 클라우드 백업은 제공하지 않습니다.

## 업데이트
한 줄 기록, 숨기기, 날짜별 목록, A4/A5 PDF 공유, 취소 버튼 제거. 달력 격자 및 결제 기능은 미구현. GitHub 저장소 루트에 이 폴더의 내용(숨김 .github 포함)을 올리고 Actions에서 Build unsigned iOS IPA를 실행할 수 있습니다. 생성물은 서명되지 않아 바로 설치 불가합니다. 무료 Apple 계정의 App Groups 제약 때문에 위젯 공유 기능은 보장되지 않습니다. 실제 빌드와 설치는 미검증입니다.
