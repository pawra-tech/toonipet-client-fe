---
name: ui-verify
description: 공통 컴포넌트 및 UI 구현을 docs/figma/ 로컬 PNG(또는 Figma MCP)와 항목별로 대조해 PASS / DIFF / 확인불가 검증 표를 작성한다. 사용자가 /ui-verify 로 호출하거나 /pr 품질 게이트에서 실행.
argument-hint: "[컴포넌트명 또는 파일 경로 (생략 시 origin/main 대비 변경된 UI 파일 전체)]"
disable-model-invocation: true
---

# /ui-verify — Figma 기준 UI 대조 검증

인자: `$ARGUMENTS` (생략 시 `git fetch origin main` 후 `git diff --name-only origin/main...HEAD`, `git diff --name-only HEAD`, `git ls-files --others --exclude-standard` 결과 중 `lib/core/theme/`, `lib/core/components/`, `lib/features/**/presentation/`, `widgetbook/` 파일을 대상으로 삼는다.)

## 1. 검증 대상 및 시안 소스 확인

- 변경된 UI 파일이 없으면 "검증할 UI 변경이 없다"고 보고하고 종료한다.
- 대조 기준 우선순위:
  1. 프로젝트 로컬 `docs/figma/` 폴더의 내보내기 PNG (`Board/Color · Primitive.png`, `Board/Color · Semantic.png`, `Board/Typography.png`, `Board/Spacing · Radius · Etc.png`, `Board/Motion.png`, `Board/Layout Rules.png`, `Board/공통 컴포넌트.png`, `Board/홈 컴포넌트.png`, `Handoff/`, 화면 PNG 등)
  2. Figma MCP 조회가 가능한 경우(Starter 플랜 한도 여유 시) 보완 조회
- 참조한 모든 로컬 PNG의 파일명과 마지막 수정 일시(`stat -f "%Sm" -t "%Y-%m-%d %H:%M" <경로>`)를 반드시 기록한다.
- 해당 컴포넌트/화면의 시안 PNG가 없으면 추측하지 말고 판정을 `확인불가`로 남긴다.

## 2. 대조 검증 절차

1. **기본 경로 (항상 실행 — 코드·토큰 vs Figma PNG):**
   - 구현 파일, `.claude/rules/design-system.md`, 대응 `widgetbook/use_cases/`, 테스트 파일을 읽는다.
   - `docs/figma/`의 해당 PNG(2x 원본)를 읽고 필요 시 색상·치수를 측정해 아래 항목을 1:1 대조한다:
     - 크기(높이·폭·최소/최대 제약)
     - 패딩·아이콘/요소 간격
     - 모서리 반경(Radius) 및 테두리(색상·굵기·정렬)
     - 타이포그래피(폰트 크기·굵기·행간·자간)
     - 상태별 색상 및 투명도 (Default / Pressed / Disabled / Selected)
     - 모션(시간·이징)
     - 디자인 토큰 준수(`AppColors`/`AppTypography`/`AppSpacing`/`AppPadding`/`AppRadius`/`AppMotion`/`AppLayout`, `AppPalette` 직접 참조·하드코딩 금지, `AppIcon` 사용)
     - `widgetbook/use_cases/` 동기화 및 위젯 테스트 존재 여부
2. **확장 경로 (선택 — Widgetbook Chrome 시각 대조):**
   - 브라우저 자동화와 Widgetbook 서버(`flutter run -t widgetbook/main.dart -d chrome`)가 이미 연결된 경우에만 렌더링 캡처와 Figma PNG를 나란히 비교한다.
   - 웹 렌더링의 폰트 힌팅 차이와 동적 상태(Pressed 등) 캡처 한계는 보조 참고 사항으로 구분 표기한다.

## 3. 출력 형식 (통과 시에도 생략 금지)

아래 형식을 빠짐없이 출력한다.

- **검증 대상:** 파일 경로 목록
- **참조 시안:** `docs/figma/...` 파일명 + 마지막 수정 날짜
- **검증 결과 요약:** `PASS N건 / DIFF N건 / 확인불가 N건`
- **항목별 대조표:** `항목 | Figma 기준 | 코드 구현 (파일:줄) | 판정 (PASS/DIFF/확인불가) | 비고`
- **디자이너 확인 필요 사항:** Figma 원본 자체의 불일치·깨짐·미확정 스펙이 발견된 경우 별도 분리 기재
- **후속 조치:** 실제 구현 오차(`DIFF`)가 있으면 수정이 필요한 구체적 항목을 정리한다.
