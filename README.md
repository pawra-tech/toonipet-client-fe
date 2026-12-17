# toonipet-client-fe

투투니펫(Toonipet) Flutter 모바일 클라이언트 저장소입니다. (Android / iOS 모바일 전용)

## 개발 환경

- **Flutter:** `3.47.3` (CI 기준 — `.github/workflows/ci.yml`과 동일 버전 권장)
- **Dart SDK:** `^3.13.3`

## 시작하기

```bash
# 의존성 설치
flutter pub get

# 앱 실행 (연결된 기기/에뮬레이터)
flutter run

# 공통 컴포넌트 카탈로그 실행 (Widgetbook, Chrome)
flutter run -t widgetbook/main.dart -d chrome
```

배포된 Widgetbook: https://pawra-tech.github.io/toonipet-client-fe/ (로컬 실행 없이 브라우저에서 열람)

- main에 화면 관련 변경(`lib/`, `widgetbook/`, `assets/`, `web/`, `pubspec.*`)이 머지되면 `.github/workflows/widgetbook-pages.yml`이 자동으로 다시 배포합니다. Actions 탭에서 수동 실행도 할 수 있습니다.
- 브라우저가 이전 버전을 캐시하고 있으면 새로고침(Shift+새로고침)으로 최신 배포를 받습니다.

## 검증 명령

```bash
# 코드 생성 (pull 후 필수, 생성 파일은 커밋하지 않음)
dart run build_runner build --delete-conflicting-outputs

# 디자인 시스템 규칙 분석기 플러그인 의존성 (clone·pull 후 필수)
dart pub get --directory tool/toonipet_lints

# 포맷 검사 및 정적 분석
git ls-files -z '*.dart' | xargs -0 dart format --output=none --set-exit-if-changed   # CI와 동일 (tool/ 포함)
# riverpod_lint·toonipet_lints 플러그인 포함 (flutter analyze는 플러그인을 읽지 않음)
# toonipet_lints: AppPalette 직접 참조·Icon(Icons.*) 금지 (디자인 시스템 규칙)
dart analyze --fatal-infos

# 전체 테스트 실행
flutter test

# 디자인 시스템 규칙 플러그인 테스트
(cd tool/toonipet_lints && dart test)

# 단일 파일 / 이름으로 골라 실행
flutter test test/core/components/icon/app_icon_test.dart
flutter test --plain-name "테스트 이름"

# 개발 중 저장 시 코드 자동 생성
dart run build_runner watch -d
```

## 폴더 구조

- `lib/core/theme/` — Figma 기반 디자인 토큰(`AppColors`, `AppTypography`, `AppSpacing`, `AppMotion`, `AppLayout`, `AppTheme`)
- `lib/core/components/<컴포넌트>/` — 공통 UI 컴포넌트, 컴포넌트마다 폴더 (`icon/`, `buttons/`, `chip/`, `badge/`, `header/`, `bottom_nav/`, `modal/`, `menu_item/`, `empty_state/`)
- `lib/core/{di,route,network,format}/` — 앱 공통 인프라 (도입 예정)
- `lib/features/<feature>/{data,domain,presentation}/` — 기능별 3계층 구조 (도입 예정)
- `test/` — `lib/` 영역을 미러링하는 위젯·단위 테스트
- `widgetbook/` — 공통 컴포넌트·화면 상태 확인용 UI 카탈로그 (GitHub Pages로 배포)
- `docs/figma/` (`.gitignore`) — 로컬 Figma 내보내기 PNG 참고 폴더
- `docs/reviews/` (`.gitignore`) — 로컬 코드·UI 리뷰 리포트 저장 폴더 (형식: 로컬 `docs/review-template.md`, `.gitignore`)
- `.claude/` — Claude Code 하네스 (규칙·스킬·에이전트·권한)
- `.agents/skills/` — Antigravity 스킬 (`cross-review`: 선택적 2차 교차 검증)

## 개발 및 AI 워크플로

- 상세 개발 규칙과 컨벤션은 [CLAUDE.md](.claude/rules/CLAUDE.md)와 `.claude/rules/`를 따릅니다.
- 작업 흐름: `/issue` → `/start` → `/commit` → `/pr` (검증 · UI 대조 · 독립 리뷰 → push 직전 정지 → PR · 머지)
- 2차 교차 검증(선택): `/pr`이 push 직전에 멈추면 Antigravity에서 `cross-review`를 실행해 같은 리포트에 Part 2를 덧붙인 뒤, 다시 진행을 지시합니다. 그 사이 수정 커밋이 생기면 `/pr`이 그 변경분만 다시 검증·리뷰한 뒤 push합니다.
