---
name: cross-review
description: >-
  Performs a comprehensive manual 2nd-pass cross-review (project rules, general
  code quality and design, Flutter performance/accessibility, Figma PNG design
  comparison, and cross-checking against existing 1st-pass Claude reports) for
  the toonipet_client_fe repository, saving the full report to docs/reviews/.
  Use when the user asks for a cross-review, 2차 교차 검증, or full PR review.
---

# Cross Review — 종합 2차 교차 검증 (Antigravity)

`toonipet_client_fe`의 변경분을 프로젝트 규칙·일반 코드 품질·디자인 정합성·1차 리뷰 사각지대 관점에서 종합 검증하는 수동 스킬이다.
표준 실행 시점은 Claude `/pr` 6단계(커밋 완료 · `git push` 직전 정지 게이트)에서 `docs/reviews/`의 Part 1과 `origin/main...HEAD` 전체 diff가 준비된 직후다. (단독 실행도 가능)

## 원칙

- **소스 코드 수정 금지:** `lib/`, `test/`, `widgetbook/`, 설정 파일은 절대로 수정하지 않고 읽기 전용으로 심사한다. 파일 쓰기는 `docs/reviews/` 아래 리포트 저장·덧붙이기만 허용한다.
- **통과 시에도 상세 근거 유지:** 문제가 없더라도 "이상 없음"으로 끝내지 않고, 확인한 규칙·파일·Figma 대조 표를 리포트에 빠짐없이 남긴다.
- **심각도 3단계 분리:** 폭넓은 설계·품질 조언을 모두 포함하되, 머지를 막아야 할 결함과 참고용 조언이 섞이지 않도록 **필수 수정(Blocking) / 권장 개선(Recommended) / 참고·트레이드오프(Note)**로 엄격히 구분한다.

## 1. 기준 문서 및 변경 범위 수집

1. 프로젝트 규칙 문서를 읽는다:
   - `.claude/rules/CLAUDE.md` (없으면 루트 `CLAUDE.md`)
   - `.claude/rules/design-system.md`
2. 현재 브랜치와 변경 범위 전체를 `/pr`과 동일한 기준으로 수집한다:
   - `git fetch origin main` (네트워크 불가 시 로컬 `main` 기준임을 리포트에 명시)
   - `git branch --show-current`
   - 커밋된 변경: `git log --oneline origin/main..HEAD`, `git diff origin/main...HEAD`
   - 커밋 안 된 변경: `git diff HEAD`
   - 추적 전 새 파일: `git ls-files --others --exclude-standard`
3. 변경된 파일이 전혀 없으면 "검증할 변경이 없다"고 보고하고 종료한다.
4. `docs/reviews/`에 현재 브랜치의 1차 Claude 리뷰 리포트(`*_<브랜치명-슬래시는-하이픈으로>.md`, 날짜 무관)가 있는지 확인하고, 여러 개면 가장 최근 날짜 파일을 읽어 둔다. 리포트 메타 정보의 `Part 1 기준 HEAD`가 현재 `HEAD`와 다르면 1차 리뷰 이후 추가된 커밋(`git log --oneline <기준>..HEAD`)을 리포트에 적고, 그 커밋은 1차 리뷰를 거치지 않았으므로 특히 꼼꼼히 본다. (Claude `/pr`이 재개 시 이 변경분을 다시 리뷰한다.)

## 2. 4축 종합 심사

### 축 1. 프로젝트 전용 규칙 준수
- `.claude/rules/CLAUDE.md` 및 `.claude/rules/design-system.md` 위반 여부:
  - 디자인 토큰 하드코딩, `lib/core/theme/` 밖 `AppPalette` 직접 참조, `Icon(Icons.*)` 사용, 공통 컴포넌트(`AppIcon`, `AppSolidButton`, `AppTextButton`, `AppChip`, `AppBadge`, `AppHeader`) 대신 Material 기본 위젯 직접 조립 여부
  - `lib/core/components/` 변경 시 `widgetbook/use_cases/`(Playground knobs 포함) 동기화 여부
  - 테스트 완료 조건(DoD): 공통 컴포넌트 위젯 테스트, 로직 단위 테스트, `fix` 회귀 테스트
  - 컨벤션: `always_use_package_imports`, `const`/트레일링 콤마, `unawaited_futures`, `only_throw_errors`, `Why` 중심 주석, 표준 `TODO` 형식, 죽은 코드·민감 정보 여부, 5 Whys 근본 원인 해결 여부

### 축 2. 일반 코드 품질 · 설계 · Flutter 품질 (전반적 리뷰)
- **로직·버그·엣지 케이스:** 경계값, null/빈 컬렉션 처리, 상태 전이 누락, 비동기 경쟁 조건·취소 누락, 컨트롤러·리스너 등 리소스 해제(`dispose`) 누수
- **설계·가독성·유지보수성:** 단일 책임 원칙(SRP), 중복 로직, 과도하거나 부족한 추상화, 네이밍 명확성, 공개 위젯/함수 API 인체공학(파라미터 설계·기본값·확장성), 향후 feature 확장 시 발목을 잡을 결합도
- **Flutter 성능·레이아웃·접근성:** 불필요한 리빌드, `const`/키 누락, 작은 화면·큰 화면 레이아웃 오버플로, 시스템 글꼴 확대(`TextScaler`) 시 잘림, 시맨틱 라벨 및 최소 터치 영역
- **테스트 실효성:** 테스트가 존재하는지를 넘어 실제 회귀를 잡아내는 의미 있는 어서션인지, 빠진 경계 시나리오가 없는지
- **보안·예외 복구:** 민감 데이터 로깅·노출, 예외 삼킴, 사용자 에러 복구 경로

### 축 3. Figma 디자인 1:1 대조 (조건부)
- 변경 파일에 `lib/core/theme/`, `lib/core/components/`, `lib/features/**/presentation/`, `widgetbook/`이 포함된 경우 수행한다.
- `docs/figma/`에서 대응하는 보드·화면 PNG를 찾아 읽고, 참조한 PNG 파일명과 마지막 수정 날짜(`stat -f "%Sm" -t "%Y-%m-%d %H:%M" <경로>`)를 기록한다.
- 크기(높이·폭), 패딩·간격, radius, 테두리, 타이포그래피, 상태별 색상·투명도(Default/Pressed/Disabled/Selected), 모션을 대조해 **`PASS / DIFF / 확인불가`** 표로 작성한다.
- Figma 시안 자체의 불일치·깨짐은 코드 결함과 구분해 "디자이너 확인 필요"로 분리한다.

### 축 4. 1차 Claude 리포트 교차 대조 (1차 리포트가 있을 경우)
- 1차 리뷰가 놓친 버그·설계·디자인 사각지대를 짚는다.
- 1차 리뷰와 판단이 다르거나 상충되는 항목이 있으면, 양쪽 근거를 나란히 정리해 사용자가 결정할 수 있게 제시한다.

## 3. 로컬 리포트 저장 (`docs/reviews/`) 및 결과 보고

1. 형식 기준: `docs/review-template.md` 템플릿 구조를 그대로 따른다.
2. 저장 경로: `docs/reviews/YYYY-MM-DD_<브랜치명-슬래시는-하이픈으로>.md` (디렉터리가 없으면 생성한다. `.gitignore` 대상이므로 커밋되지 않는다.)
   - 1단계 4번에서 찾은 1차 리포트가 있으면 (날짜가 달라도) 새 파일을 만들지 말고 그 파일에 이어 쓴다. 덮어쓰지 말고 상단 `종합 요약`의 2차 행을 갱신한 뒤 파일 끝의 ``## Part 2. 2차 교차 검증 (Antigravity · `cross-review`)`` 섹션(제목은 `Part 2.`로 시작하는 줄로 찾는다)을 채운다.
   - 1차 리포트가 없으면 `docs/review-template.md` 형식으로 당일 날짜 새 리포트를 만들고 Part 1은 `미실행`으로 표기한 뒤 Part 2를 채운다.
   - 템플릿 파일이 없으면 메타 정보 → 종합 요약 표(1차·2차 행) → Part 1 → Part 2(2-1 필수 수정 ~ 2-7 디자이너 확인) 순서로 같은 구조를 직접 만든다.
3. 최종 판정 기준:
   - `CHANGES_REQUESTED`: 필수 수정(Blocking) 또는 Figma `DIFF`가 1건 이상
   - `PASS_WITH_NOTES`: 필수 수정·`DIFF`는 0건이지만 권장 개선(Recommended)이 1건 이상
   - `PASS`: 필수 수정·`DIFF`·권장 개선 모두 0건 (참고·Note만 있는 경우 포함)
4. 채팅에는 핵심 판정·건수 요약(필수/권장/참고), 가장 중요한 포인트 2~3개, 저장된 리포트 파일 링크를 간결하게 보고한다.
