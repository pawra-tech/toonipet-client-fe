# CLAUDE.md (`toonipet_client_fe`)

투투니펫 (Toonipet) Flutter 모바일 클라이언트 저장소의 개발 및 AI 에이전트 실행 기준입니다.

## 1. 프로젝트 범위 및 작업 원칙

- **지원 플랫폼:** Android, iOS 모바일 전용입니다. `linux`, `windows`, `web` 등 미사용 플랫폼 설정이나 데스크톱/웹 전용 코드는 추가하지
  않습니다.
- **변경 범위 제한:** 요청받은 기능·이슈와 직접 관련된 파일만 수정하고, 요청하지 않은 광범위한 리팩토링이나 무관한 파일 변경은 하지 않습니다.
- **작업 순서:** 이슈 확인/등록 → 브랜치 생성 → 기능/수정 커밋 → 검증 후 PR/머지 순으로 진행합니다.

## 2. 브랜치 및 커밋 규칙

- **브랜치:** `feat/<기능명>`, `fix/<버그명>`, `refactor/<대상>`, `chore/<설정-또는-문서>` 형태를 사용합니다.
- **커밋 메시지:** 변경 목적과 내용이 드러나게 간결하게 작성합니다. (예: `feat: 카카오 소셜 로그인 인증 요청 추가`)
- **PR 머지:** merge commit 방식(`/ship`)으로 머지해 브랜치의 작업 커밋이 main에 그대로 남습니다. 그래서 중간 커밋도 `<type>: <요약>` 형식으로 하나의 의미 있는 변경 단위를 담고, `수정`·`wip` 같은 의미 없는 메시지는 쓰지 않습니다.
- **보안 점검:** API 키, 시크릿, Access/Refresh 토큰 등 민감 정보나 디버그용 임시 값이 커밋에 포함되지 않도록 주의합니다.

## 3. 아키텍처 및 인증·세션 규칙

- **계층 분리:** UI (Widget)에 비즈니스 로직, 네트워크 요청, 스토리지 직접 접근을 두지 않고 상태관리·도메인/유스케이스·데이터/리포지토리 계층으로 책임을
  나눕니다.
- **인증 및 토큰 캡슐화:**
    - 카카오/구글/애플 소셜 인증 결과 전달, 회원가입용 토큰 vs 정식 Access/Refresh 토큰 처리, 토큰 저장·갱신 로직은 `AuthRepository` 및 관련
      데이터/서비스 계층 안에 캡슐화합니다.
    - 토큰 저장소는 `FlutterSecureStorage`를 사용하며, Access Token (단기)과 Refresh Token (장기) 역할을 구분해 관리합니다.

## 4. 상태관리, 비동기, 예외 규칙

- **상태관리:** Riverpod을 사용하고 `riverpod_lint` 규칙을 준수합니다.
- **비동기 및 예외:**
    - `Future`를 의도치 않게 방치하지 않도록 (`unawaited_futures`) 비동기 흐름을 명확히 처리합니다.
  - 예외는 `only_throw_errors` 규칙에 맞춰 throw하고, 화면에서는 사용자 안내 메시지로 변환해 표시합니다.

## 5. 코드 스타일 및 검증 루틴

- `analysis_options.yaml`의 린트 규칙 (`require_trailing_commas`, `prefer_const_*` 등)과
  `formatter.trailing_commas: preserve` 설정을 유지합니다.
- 코드 작성·수정 후에는 `flutter analyze`와 관련 테스트 (`flutter test`)를 실행해 경고나 오류가 없는지 확인합니다.

## 6. 네이밍 및 코딩 컨벤션

- **언어:** 코드 식별자 (클래스, 함수, 변수, 파일명)와 API 스펙 매핑은 영어를 사용하고, 주석·커밋 메시지·사용자 화면 문구는 한국어를 기본으로 합니다.
- **파일 및 폴더명:** `snake_case`를 사용합니다. 기능 단위로 묶되 역할이 드러나는 접미사 (`_repository.dart`, `_datasource.dart`,
  `_provider.dart` 또는 `_viewmodel.dart`, `_page.dart` 등)를 일관되게 유지합니다.
- **식별자 네이밍:**
    - 클래스/위젯/모델/예외: `UpperCamelCase`
    - 변수/함수/파라미터: `lowerCamelCase`
    - `bool` 변수 및 getter: `is`, `has`, `can` 등 상태/여부가 드러나는 접두사 사용
    - 함수: 동사 + 목적어 형태 `get`, `check`, `show` 등 함수가 하는 동작을 명확히 드러내도록 동사로 사용
- **위젯 및 레이아웃 작성:**
    - `build()` 메서드가 너무 길어지지 않도록 의미 있는 단위 위젯으로 분리합니다.
    - `const` 생성자와 트레일링 콤마를 적극 활용해 Diff가 깔끔하게 유지되도록 합니다.
- **금지/주의 패턴:** 의미 없는 축약어 (`mgr`, `cnt`, `tmp` 등) 남발을 피하고, 한 파일에 서로 무관한 다수의 화면/로직을 몰아넣지 않습니다.

## 7. 주석 규칙 (Comment Guidelines)
- **Why 중심 작성:** 코드 자체로 알 수 있는 동작 설명(`What`)은 생략하고, 비즈니스 규칙·예외 처리 이유·외부 제약(`Why`)만 작성한다.
- **Doc Comment (`///`):** 도메인 엔티티, Repository 인터페이스, 공용 유틸 및 핵심 비즈니스 메서드에는 역할과 주의사항을 `///`로 명시한다.
- **표준 태그 사용:** 미완성·확인 필요 사항은 `// TODO(이슈/기능ID): 내용` 형식을 사용하며, 주석 처리된 미사용 코드는 커밋하지 않는다.
- **동기화 원칙:** 로직 변경 시 관련 주석을 반드시 함께 수정하거나 삭제한다.

## 8. 디자인 토큰 (`lib/core/theme/`)

- **출처:** Figma `투투니펫` 파일 › `Foundations` 섹션 (fileKey `ozd4HaHXjRHOblRV8BjUnT`, node `823:3363`). 토큰 이름은 Figma 이름을 camelCase로 옮긴 것이다 (`spacing-s12` → `AppSpacing.s12`).
- **하드코딩 금지:** 색상·폰트·간격·radius·애니메이션 시간은 `AppColors`, `AppTypography`, `AppSpacing`/`AppPadding`, `AppRadius`, `AppMotion` 상수만 사용한다. `AppPalette`(primitive)는 위젯에서 직접 쓰지 않는다.
- **텍스트:** `AppTypography.*`는 색상이 없으므로 `.copyWith(color: AppColors.text*)`로 지정한다. 폰트는 Noto Sans KR 400/500/700만 번들되어 있다.
- **아이콘:** Flutter 기본 `Icon(Icons.*)`은 쓰지 않고 `AppIcon(AppIcons.*)`(`lib/core/components/app_icon.dart`)만 사용한다. 사이즈는 `AppIconSize.l/m/s`(24/20/16)만 쓰며, 사이즈별로 선 굵기가 다른 SVG가 따로 있으므로 임의 크기로 늘리지 않는다. Fill 스타일은 `hasFill`인 아이콘에만 있다. 색은 `color`를 생략하면 주변 `IconTheme` → `AppColors.iconPrimary` 순으로 정해진다. Figma `Line/Icon-M/chevron-left` → `AppIcon(AppIcons.chevronLeft, size: AppIconSize.m)`.
- **다크 모드 미지원:** `AppTheme.light` 하나만 사용한다.
- **Layout Rules (Figma 기준):** 화면 단위 여백(좌우·헤더 아래·섹션 사이·묶음 사이·하단 CTA)은 `AppLayout`(`lib/core/theme/app_layout.dart`) 상수를 쓰고, 좌우 끝까지 닿아야 하는 화면은 직접 생략한다. 화면 좌우 여백·카드 패딩 `p8`(16), 섹션 사이 `s12`(24), 관련 요소 묶음 `s8`(16), 카드 사이·썸네일→내용 `s6`(12), 제목→설명·정보 행 사이 `s4`(8), 라벨→값·카드 제목→설명 `s2`(4), 카드 radius `r6`(12) / 큰 카드 `r8`(16).
- **Motion:** 모든 전환은 `AppMotion.curve`(easeOut) + 용도별 시간(push 300, contentSwitch 120, sheet/panel 350, modal·menu·buttonState 200ms). 모달 딤은 `overlayScrim`(40%), 메뉴 딤은 `overlayHover`(10%).

## 9. Widgetbook (UI 카탈로그, `widgetbook/`)

- **용도:** 개발팀이 공통 컴포넌트를 variant·사이즈·상태별로 확인하는 개발 전용 카탈로그다. `widgetbook`은 dev_dependency라 앱 빌드에 포함되지 않으며, 모바일 전용 원칙의 예외로 웹(Chrome)에서 실행한다.
- **구조:** 진입점은 `widgetbook/main.dart`, 컴포넌트별 use case는 `widgetbook/use_cases/*_use_cases.dart`. 본 앱과 같은 패키지라 assets·폰트·`AppTheme`을 그대로 쓴다.
- **동기화 규칙:** `lib/core/components/`의 공통 컴포넌트를 추가하거나 파라미터를 바꾸면 해당 use case(Playground knobs 포함)도 같은 커밋에서 함께 갱신한다.

## Commands

```bash
flutter pub get                      # install dependencies
flutter run                          # run on connected device/emulator
flutter run -t widgetbook/main.dart -d chrome   # component catalog (Widgetbook)
flutter analyze                      # lint (flutter_lints; platform dirs excluded in analysis_options.yaml)
dart format .                        # format
dart run build_runner build -d       # generate *.g.dart / *.freezed.dart (not committed; run after pull)
dart run build_runner watch -d       # regenerate on save during development
flutter test                         # run all tests
flutter test test/foo_test.dart      # run a single test file
flutter test --plain-name "name"     # run tests matching a name
```