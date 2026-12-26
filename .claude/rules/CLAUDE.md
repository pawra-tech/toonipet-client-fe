# CLAUDE.md (`toonipet_client_fe`)

투투니펫 (Toonipet) Flutter 모바일 클라이언트 저장소의 개발 및 AI 에이전트 실행 기준입니다.

> **개발 체계:** 클라이언트는 현재 1인 개발입니다. 팀 공유 설정과 개인 설정을 나누지 않고 `.claude/settings.json` 하나로 관리하며, 사용자가 요청한 커밋·push·PR 생성은 재확인 없이 진행합니다 (문제가 있으면 `/pr` 품질 게이트에서 멈춤). 단, `/pr`은 push 직전에 의도적으로 한 번 멈춰 선택적 2차 교차 검증(Antigravity `cross-review`) 기회를 둡니다. 클라이언트 개발자가 늘어나면 개인 설정 분리를 다시 검토합니다.

## 1. 프로젝트 범위 및 작업 원칙

- **지원 플랫폼:** Android, iOS 모바일 전용입니다. `linux`, `windows`, `web` 등 미사용 플랫폼 설정이나 데스크톱/웹 전용 코드는 추가하지 않습니다. (개발 전용 Widgetbook의 Chrome 실행만 예외)
- **변경 범위 제한:** 요청받은 기능·이슈와 직접 관련된 파일만 수정하고, 요청하지 않은 광범위한 리팩토링이나 무관한 파일 변경은 하지 않습니다.
- **불확실성 중단 원칙:** 요구사항 모호성, Figma 시안 수치 불일치, 미확정 API 스펙을 만나면 임의로 가정해 구현하지 않고 작업을 멈춘 뒤 사용자에게 확인하거나 `// TODO(이슈/기능ID): 내용`으로 남깁니다.
- **하네스 변경 관리:** `CLAUDE.md`, `.claude/rules/`, `.claude/skills/`, `.claude/agents/`, `.claude/settings.json`, `.agents/skills/` 수정도 일반 코드와 동일하게 PR로 리뷰·관리합니다.
- **작업 순서:** 이슈 등록(`/issue`) → 브랜치 생성(`/start`) → 중간 커밋(`/commit`) → 검증·리뷰·PR·머지(`/pr`).

## 2. 브랜치 · 커밋 · 보안 규칙

- **브랜치:** `feat/<기능명>`, `fix/<버그명>`, `refactor/<대상>`, `chore/<설정-또는-문서>` 형태를 사용합니다.
- **커밋 메시지:** `<type>: <한국어 요약>` 형식으로 하나의 의미 있는 변경 단위를 간결하게 작성합니다. (예: `feat: 카카오 소셜 로그인 인증 요청 추가`)
- **PR 머지:** merge commit 방식(`/pr`)으로 머지해 브랜치의 작업 커밋이 `main`에 그대로 남습니다. 중간 커밋도 `수정`·`wip` 같은 의미 없는 메시지는 쓰지 않습니다.
- **보안 점검:** API 키, 시크릿, Access/Refresh 토큰, 민감 설정 파일이나 디버그 임시 값이 커밋에 포함되지 않도록 합니다 (1차 차단은 `.gitignore`로 강제).

## 3. 아키텍처 · 상태관리 · 인증·세션 기준

- **계층 분리 (feature 개발 시 적용):** UI (Widget)에 비즈니스 로직, 네트워크 요청, 스토리지 직접 접근을 두지 않고 `presentation` / `domain` / `data` 계층으로 책임을 나눕니다.
- **인증 및 토큰 캡슐화 (도입 예정):**
  - 소셜 인증 결과 전달, 회원가입 임시 토큰 vs 정식 Access/Refresh 토큰 처리, 저장·갱신 로직은 `AuthRepository` 및 하위 데이터/서비스 계층에 캡슐화합니다.
  - 토큰 저장소는 `FlutterSecureStorage`를 도입해 Access Token(단기)과 Refresh Token(장기) 역할을 구분 관리합니다.
- **상태관리:** `flutter_riverpod`(3.x)과 `riverpod_lint`(분석 플러그인)를 사용하며, 앱 루트와 Widgetbook은 `ProviderScope`로 감쌉니다.
- **MVVM 구성:** 화면(Widget)은 그리기만 하고, 화면마다 `<화면>_viewmodel.dart`(위치는 아래 presentation 폴더 구성 참고)의 Riverpod `Notifier`/`AsyncNotifier`를 뷰모델로 둡니다. 뷰모델은 출처별 데이터 provider(`<화면>_provider.dart`)를 조합해 화면 상태(`<화면>UiState`)를 만들고 사용자 동작(다시 시도·제출 등)을 메서드로 제공합니다. 위젯에서 provider를 직접 `invalidate`하거나 여러 `AsyncValue`를 조합하지 않습니다.
- **presentation 폴더 구성:** 화면이 하나인 feature는 `presentation/` 아래에 뷰모델·provider를 두고 `page/`·`widgets/`로 나눕니다. 화면이 여럿인 feature(예: `mission`)는 `presentation/<화면>/`에 그 화면의 page·뷰모델·`widgets/`를 모으고, 여러 화면이 함께 쓰는 provider·위젯만 `presentation/` 바로 아래(`widgets/` 포함)에 둡니다. 화면 폴더끼리는 서로 import하지 않고, 다른 화면의 데이터를 갱신할 때는 공용 provider를 거칩니다 (예: 업로드 제출 후 `missionsProvider` 무효화).
- **유스케이스:** 레포지토리 호출을 그대로 전달하기만 하는 유스케이스는 만들지 않습니다. 레포지토리 둘 이상을 엮는 흐름이나 여러 화면이 공유하는 비즈니스 규칙만 `domain/<동작>_usecase.dart`로 둡니다. 단일 모델의 계산 규칙(예: 진행률)은 도메인 모델에 둡니다.
- **데이터 모델:** API 응답 모델(`data/`, `<대상>Response`)과 도메인 모델(`domain/`)은 `freezed`(+ `json_serializable`)로 작성합니다. freezed 4.x 문법(`@freezed abstract class X with _$X`)을 따르고, 화면의 로딩·에러·데이터 상태는 Riverpod `AsyncValue`로 다루므로 freezed union으로 따로 만들지 않습니다.
- **비동기 및 예외:** `Future`를 방치하지 않도록(`unawaited_futures`) 비동기 흐름을 명확히 처리하고, 예외는 `only_throw_errors` 규칙에 맞춰 throw한 뒤 화면에서는 사용자 안내 메시지로 변환해 표시합니다.

## 4. 코드 스타일 · 검증 · 테스트 · 디버깅

- **린트 및 포맷:** `analysis_options.yaml`의 규칙 (`always_use_package_imports`, `require_trailing_commas`, `prefer_const_*` 등)과 `formatter.trailing_commas: preserve`를 유지합니다.
- **검증 루틴:** 코드 작성·수정 후 `dart analyze --fatal-infos`와 `flutter test`를 실행해 경고나 오류가 없는지 확인합니다.
- **테스트 완료 조건 (DoD):** `test/`는 `lib/` 디렉터리 (영역) 구조를 미러링하며 한 폴더 안의 관련 파일 묶음 테스트 (예: `buttons/app_buttons_test.dart`)는 허용하되, 서로 다른 컴포넌트 폴더를 한 테스트 파일로 묶지 않습니다.
  - 공통 컴포넌트 추가·수정: 변형·사이즈·비활성·주요 상호작용 위젯 테스트 필수
  - 도메인·데이터 로직: 정상 및 실패·예외 단위 테스트 필수
  - 버그 수정(`fix`): 수정 전 실패·수정 후 통과하는 회귀 테스트 필수
- **근본 원인 추적 (5 Whys):** 버그 수정 시 표면 증상만 회피하지 않고 "왜"를 단계적으로 파고들어 근본 원인을 확인한 뒤 수정합니다.

## 5. 네이밍 · 코딩 컨벤션 · 주석

- **언어:** 코드 식별자(클래스·함수·변수·파일명)와 API 스펙 매핑은 영어, 주석·커밋 메시지·사용자 문구는 한국어를 기본으로 합니다.
- **파일·식별자:** 파일·폴더는 `snake_case` + 역할 접미사(`_repository.dart`, `_datasource.dart`, `_provider.dart`/`_viewmodel.dart`, `_page.dart`). 클래스/위젯 `UpperCamelCase`, 변수/함수 `lowerCamelCase`, `bool`은 `is`/`has`/`can`, 함수는 동사+목적어 형태를 사용합니다.
- **Repository 구현 네이밍:** 인터페이스는 `domain/<대상>_repository.dart`의 `<대상>Repository`(abstract), 실제(API) 구현체는 `data/<대상>_repository_impl.dart`의 `<대상>RepositoryImpl`, API 연동 전 가짜 구현은 `data/fake_<대상>_repository.dart`의 `Fake<대상>Repository`, 테스트 대역은 `test/`에서 `Mock<대상>Repository`로 둡니다. 화면·provider는 인터페이스 타입만 참조하고, provider에서 Fake ↔ Impl을 교체합니다.
- **위젯 및 금지 패턴:** `build()` 비대화 방지(의미 단위 위젯 분리), `const` 생성자와 트레일링 콤마 활용, 의미 없는 축약어(`mgr`, `cnt`, `tmp`) 남발 및 한 파일에 무관한 로직 혼재 금지.
- **주석:** 동작 설명(`What`)은 생략하고 규칙·이유·제약(`Why`)만 작성합니다. 도메인 엔티티·Repository 인터페이스·공용 유틸·핵심 메서드에는 Doc Comment(`///`)를 남기며, 미완성 사항은 `// TODO(이슈/기능ID): 내용`만 허용하고 죽은 주석 코드는 커밋하지 않습니다. 로직 변경 시 주석도 함께 동기화합니다.

## 6. 상세 규칙 및 하네스 구성

- **UI · 디자인 토큰 · 공통 컴포넌트 · Widgetbook:** `.claude/rules/design-system.md` (관련 경로 작업 시 자동 로드)
- **품질 게이트:** 공통 컴포넌트 UI 검증 `/ui-verify` (`.claude/skills/ui-verify/SKILL.md`), 독립 읽기 전용 리뷰 `code-reviewer` (`.claude/agents/code-reviewer.md`), 선택적 2차 교차 검증 Antigravity `cross-review` (`.agents/skills/cross-review/SKILL.md`, `/pr` push 직전 정지 구간에서 수동 실행), 상세 리뷰 리포트 로컬 보관 `docs/reviews/` (`.gitignore`, 형식은 로컬 `docs/review-template.md`), 로컬 Figma PNG `docs/figma/` (`.gitignore`)
- **권한:** `.claude/settings.json`에서 조회·검증·커밋·push·PR 생성은 자동 허용, `gh pr merge`는 항상 확인, force push는 차단합니다. (`CLAUDE.local.md`, `.claude/settings.local.json`은 자동 생성될 수 있어 `.gitignore`에 남겨 둡니다.)

## 명령어

일반 Flutter 명령(`flutter pub get`·`run`·`test`, `dart format`)은 표준대로 쓰고, 전체 목록은 `README.md`에 있습니다. 이 저장소에서만 필요한 것:

- 생성 파일(`*.g.dart`, `*.freezed.dart`)은 커밋하지 않으므로 pull 후 `dart run build_runner build -d`로 다시 생성합니다 (생성하지 않으면 빌드·분석이 실패합니다).
- 디자인 시스템 규칙(`AppPalette` 직접 참조·`Icon(Icons.*)` 금지)은 `tool/toonipet_lints`(분석기 플러그인)가 `dart analyze`에서 검사합니다. 별도 패키지라 clone·pull 후 `dart pub get --directory tool/toonipet_lints`를 한 번 실행하고, 규칙을 고치면 그 폴더에서 `dart test`로 확인합니다.
- Widgetbook 실행: `flutter run -t widgetbook/main.dart -d chrome`.
- 정적 분석은 `dart analyze --fatal-infos`를 씁니다. `riverpod_lint`·`toonipet_lints`는 `analysis_options.yaml`의 `plugins:`로 설치되는 플러그인이라 `flutter analyze`에서는 로드되지 않고, 버전도 `pubspec.yaml`과 별도로 관리합니다 (Riverpod·Dart SDK 메이저 업그레이드 시 함께 올림). 플러그인들은 한 묶음으로 해석되므로 `tool/toonipet_lints/pubspec.yaml`의 `analyzer`·`analysis_server_plugin` 고정 버전도 `riverpod_lint`가 요구하는 범위에 맞춰 같이 올립니다.
