---
paths:
  - "lib/core/theme/**"
  - "lib/core/components/**"
  - "lib/features/**/presentation/**"
  - "widgetbook/**"
---

# 디자인 시스템 · 공통 컴포넌트 · Widgetbook 규칙

## 1. Figma 출처 및 검증 기준

- **원본 파일:** Figma `투투니펫` 파일 › `Foundations` 섹션 (fileKey `ozd4HaHXjRHOblRV8BjUnT`, node `823:3363`) 및 공통 컴포넌트·화면 보드.
- **토큰 이름:** Figma 이름을 camelCase로 옮긴 것이다 (`spacing-s12` → `AppSpacing.s12`).
- **조회 및 대체 경로:** Figma MCP 조회가 가능하면 MCP를 사용하고, Starter 플랜 한도 초과 등으로 접근이 막히면 프로젝트 로컬 `docs/figma/` (`.gitignore`)에 내보낸 PNG를 기준으로 색상·치수·타이포그래피·상태를 대조한다.
- **PNG 신선도 표기:** 로컬 PNG로 검증할 때는 반드시 참조한 PNG 파일명과 마지막 수정 날짜를 리포트에 함께 기록한다.
- **시안 불일치 처리:** Figma 컴포넌트 간 수치 불일치나 깨짐을 발견하면 임의로 맞추지 말고 사용자에게 확인한다.

## 2. 디자인 토큰 (`lib/core/theme/`)

- **하드코딩 금지:** 색상·그라데이션·폰트·간격·패딩·radius·테두리 굵기·투명도·모션·화면 여백은 `AppColors`, `AppGradients`, `AppTypography`, `AppSpacing`, `AppPadding`, `AppRadius`, `AppBorderWidth`, `AppOpacity`, `AppMotion`, `AppLayout` 상수만 사용한다.
- **Primitive 금지:** `AppPalette`는 `lib/core/theme/` 내부에서만 쓰고 위젯에서 직접 참조하지 않는다 (`tool/toonipet_lints`의 `avoid_app_palette_outside_theme`가 IDE·`dart analyze`·CI에서 차단).
- **텍스트:** `AppTypography.*`는 색상이 없으므로 `.copyWith(color: AppColors.text*)`로 지정한다. 폰트는 Noto Sans KR 400/500/700만 번들되어 있다.
- **다크 모드 미지원:** `AppTheme.light` 하나만 사용한다.
- **Layout Rules (Figma 기준):** 화면 단위 여백(좌우·헤더 아래·섹션 사이·묶음 사이·하단 CTA)은 `AppLayout`(`lib/core/theme/app_layout.dart`) 상수를 쓰고, 좌우 끝까지 닿아야 하는 화면은 직접 생략한다. 하단 CTA는 `AppLayout.bottomCtaPaddingOf(MediaQuery.paddingOf(context).bottom)`으로 감싸 하단 안전 영역이 0인 기기에서도 최소 16을 띄운다. 화면 좌우 여백·카드 패딩 `p8`(16), 섹션 사이 `s12`(24), 관련 요소 묶음 `s8`(16), 카드 사이·썸네일→내용 `s6`(12), 제목→설명·정보 행 사이 `s4`(8), 라벨→값·카드 제목→설명 `s2`(4), 카드 radius `r6`(12) / 큰 카드 `r8`(16).
- **글자 배율 상한:** 앱 전체 글자 배율은 `AppTypography.maxTextScaleFactor`(1.3)까지만 키운다(`MaterialApp.router` `builder`의 `MediaQuery.withClampedTextScaling`, 하한 없음). 레이아웃은 1.3배까지만 맞추면 되며, 완전 고정(1배)은 접근성 때문에 하지 않는다. 높이가 고정된 컴포넌트(헤더 제목·액션 전체, 바텀내비 라벨, 포인트 칩)는 앱 상한이 닿지 않는 Widgetbook·단독 위젯 테스트에서도 안전하도록 같은 상수로 직접 제한하고, Widgetbook `TextScaleAddon` 최대값도 이 상수를 쓴다.
- **Motion:** 모든 전환은 `AppMotion.curve`(easeOut) + 용도별 시간(push 300, contentSwitch 120, sheet/panel 350, modal·menu·buttonState 200ms). 모달 딤은 `overlayScrim`(40%), 메뉴 딤은 `overlayHover`(10%).

## 3. 공통 컴포넌트 우선 사용 (`lib/core/components/`)

화면에서 Flutter 기본 Material 위젯(`Icon`, `FilledButton`, `TextButton`, `AppBar`, `Chip` 등)을 직접 조립하지 않고 프로젝트 공통 컴포넌트를 우선 사용한다. 새 공통 컴포넌트를 추가하면 아래 목록도 같은 PR에서 갱신한다.

- **배치 규칙:** Figma `공통 컴포넌트` 보드에 있는 위젯만 `lib/core/components/<컴포넌트>/`에 `App` 접두사로 둔다. 파일이 하나여도 컴포넌트마다 폴더를 만들어(`badge/app_badge.dart`, `buttons/app_solid_button.dart` 등) Figma 컴포넌트 1개(버튼처럼 한 묶음으로 정의된 경우는 그 묶음) = 폴더 1개로 맞추고, 테스트(`test/core/components/<컴포넌트>/`)도 같은 구조로 둔다. 한 기능에서만 쓰는 위젯(`홈 컴포넌트`, `미션 컴포넌트` 등)은 `lib/features/<기능>/presentation/widgets/`(화면이 여럿인 기능은 그 화면 폴더의 `<화면>/widgets/`, 여러 화면이 함께 쓰면 `presentation/widgets/`)에 두고, 두 번째 기능에서 필요해지면 그때 `core/components/`로 승격한다.
- **화면 구조와 분리:** 공통 컴포넌트는 UI만 담당한다. 탭 목록·라우트 연결·선택 상태 보관 같은 앱 구조는 `lib/core/route/`(예: 바텀내비를 쓰는 Shell)에서 조립한다.

| 컴포넌트 | 경로 | 용도 및 주의사항 |
| :--- | :--- | :--- |
| `AppIcon` | `lib/core/components/icon/app_icon.dart` | `Icon(Icons.*)` 사용 금지(`avoid_material_icon`이 IDE·`dart analyze`·CI에서 차단). `AppIconSize.l/m/s`(24/20/16)만 사용하며 임의 크기 확대 금지. Fill 스타일은 `hasFill` 아이콘만 지원. `color` 생략 시 주변 `IconTheme` → `AppColors.iconPrimary` 순 적용. 예: Figma `Line/Icon-M/chevron-left` → `AppIcon(AppIcons.chevronLeft, size: AppIconSize.m)` |
| `AppSolidButton` | `lib/core/components/buttons/app_solid_button.dart` | 채움 버튼 (`AppButtonVariant`, `AppButtonSize.l/m/s`, `onPressed: null` 비활성, `isExpanded`) |
| `AppTextButton` | `lib/core/components/buttons/app_text_button.dart` | 텍스트 버튼 (`TextButtonVariant.primary/danger/brand`, `AppButtonSize.l/m/s`, `onPressed: null` 비활성) |
| `AppChip` | `lib/core/components/chip/app_chip.dart` | 선택형 칩 (`AppChipType.fill/outline`, `AppChipSize`, `isSelected`, `onTap: null` 비활성) |
| `AppBadge` | `lib/core/components/badge/app_badge.dart` | 표시 전용 뱃지 (`AppBadgeColor`, `AppBadgeSize`, 탭 불가). 라벨 앞 아이콘은 `leadingIcon`(null이면 없음, Fill이 있는 아이콘은 Fill)으로 켠다(Figma에 없는 확장, 미션 보상 뱃지용) |
| `AppHeader` | `lib/core/components/header/app_header.dart` | 화면 상단 앱바 (`AppHeader`, `AppHeader.logo`, 아이콘 액션 최대 3개 또는 텍스트 액션 1개). 아이콘·텍스트로 안 되는 요소만 `AppHeaderAction.custom(child:)` 1개로 넣는다(Figma에 없는 확장). 바텀내비 탭 화면처럼 Scaffold가 없는 곳에서는 appBar 대신 화면 맨 위에 그대로 놓는다(상태바 여백을 직접 채움) |
| `AppBottomNav` | `lib/core/components/bottom_nav/app_bottom_nav.dart` | 하단 플로팅 탭바 (`destinations`·`currentIndex`·`onTap`, 선택 상태는 바깥에서 관리). 앱에서는 `lib/core/route/app_shell.dart`의 `AppShellScaffold`가 `Scaffold(extendBody: true, bottomNavigationBar:)`로 조립하며(탭 목록 `navDestinations`는 `app_router.dart`) 탭 아이콘은 `hasFill`만 가능. 인디케이터는 `AppMotion.tabIndicatorSpring`으로 이동 |
| `AppModal` | `lib/core/components/modal/app_modal.dart` | 가운데 다이얼로그. `showAppModal(context, AppModal.alert(...) / AppModal.confirm(...))`로 띄우며 확인 `true`·취소 `false`·뒤로가기 `null`을 돌려준다. Confirm의 확인 버튼은 `confirmVariant`(brand/danger). 딤 탭으로는 닫히지 않음. 기본은 최상위 Navigator(바텀내비까지 덮음)이고, 바텀내비 없는 최상위 화면은 `useRootNavigator: false`로 가장 가까운 Navigator에 띄운다(Widgetbook 기기 프레임 안에 뜸) |
| `AppMenuItem` | `lib/core/components/menu_item/app_menu_item.dart` | 더보기(⋯) 메뉴 항목 한 줄 (`AppMenuItemVariant.normal/danger`, 최소 높이 52, 메뉴 폭만큼 채움) |
| `AppEmptyState` | `lib/core/components/empty_state/app_empty_state.dart` | 빈 목록 안내 (제목·설명·선택 버튼 Secondary M, 가운데 정렬). 화면 내 위치는 부모가 정함 |

## 4. Widgetbook 동기화 (`widgetbook/`)

- **용도:** 공통 컴포넌트를 variant·사이즈·상태별로, 화면을 데이터 상태별로 확인하는 카탈로그다. main 머지 시 GitHub Pages(`.github/workflows/widgetbook-pages.yml`)로 배포되어 디자이너·기획·백엔드도 브라우저에서 열람한다. `widgetbook`은 `dev_dependency`라 앱 빌드에 포함되지 않으며, 모바일 전용 원칙의 예외로 웹(Chrome)에서 실행한다.
- **구조:** 진입점은 `widgetbook/main.dart`, 공통 컴포넌트 use case는 `widgetbook/use_cases/components/*_use_cases.dart`, 기능 화면·위젯 use case는 `widgetbook/use_cases/<기능>/`(예: `home/`). 본 앱과 같은 패키지라 assets·폰트·`AppTheme`을 그대로 쓴다.
- **동기화 규칙:** `lib/core/components/`의 공통 컴포넌트를 추가하거나 공개 파라미터·변형을 바꾸면 해당 use case(Playground knobs 포함)도 같은 커밋에서 함께 갱신한다.
