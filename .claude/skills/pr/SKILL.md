---
name: pr
description: 기능(이슈) 작업이 끝났을 때 로컬 검증 → 1차 Claude 독립 리뷰·UI 대조 → Part 1 저장 → 커밋 → push 직전 정지(선택적 Antigravity 교차검증 구간) → push → PR 생성 → CI 확인 → merge commit 머지 → 로컬 main 최신화까지 진행한다. 작업 중간 커밋은 /commit 이 담당. 사용자가 /pr 으로 직접 호출할 때만 사용.
argument-hint: "[PR 제목 (선택)]"
disable-model-invocation: true
---

# /pr — 기능 마무리: 품질 게이트부터 로컬 main 최신화까지

인자: `$ARGUMENTS` (비어 있으면 브랜치 전체 변경을 보고 PR 제목을 직접 작성)

Claude Code 내장 `/ship`과 이름이 겹치면 이 스킬 대신 내장 명령이 실행되므로 이름을 `/pr`로 둔다.

**브랜치의 기능이 완성됐을 때만** 사용한다. 작업 중간 저장은 `/commit`을 쓴다. `/pr`을 실행하면 머지까지 진행되므로, 브랜치 상태가 아직 미완성으로 보이면(커밋 메시지·본문에 `WIP`가 있거나 이슈의 작업 내용 체크리스트가 대부분 남아 있는 경우 등) 진행 전에 사용자에게 확인한다.

아래 단계를 순서대로 진행한다. **어느 단계든 실패하면 즉시 멈추고** 원인과 출력을 사용자에게 보고한다. 실패를 우회하기 위해 `--no-verify`, `--force`, 체크 무시 머지(`--admin`) 등을 쓰지 않는다.

## 1. 사전 확인

- 먼저 `git fetch origin main`으로 원격 main을 최신화한다. 로컬 `main`은 오래됐거나 앞서 있을 수 있으므로 이후 모든 비교 기준은 `origin/main`이다.
- `git status --short`, `git branch --show-current`, `git diff --stat`, `git log --oneline origin/main..HEAD`로 현재 상태와 브랜치 누적 커밋을 파악한다.
- 커밋 안 된 변경도 없고 `origin/main` 대비 커밋도 없으면 "배포할 변경이 없다"고 알리고 종료한다.
- 스테이징 대상에 민감 파일(`.env*`, `env/*.json`, `*.jks`, `*.keystore`, `key.properties`, `local.properties`, `GoogleService-Info.plist`, `google-services.json` 등)이나 토큰·키 문자열이 있으면 **멈추고 사용자에게 확인**한다.

## 2. 브랜치

- 현재 브랜치가 `main`이면 변경 내용에 맞춰 새 브랜치를 만든다: `feat/<기능명>`, `fix/<버그명>`, `refactor/<대상>`, `chore/<설정-또는-문서>` (CLAUDE.md 규칙).
- 이미 작업 브랜치라면 그대로 사용한다.

## 3. 로컬 검증 (CI와 동일)

```bash
dart run build_runner build --delete-conflicting-outputs   # pubspec.yaml에 build_runner가 있을 때만
dart pub get --directory tool/toonipet_lints   # 분석기 플러그인 패키지 (받지 않으면 analyze가 실패)
git ls-files -z '*.dart' | xargs -0 dart format --output=none --set-exit-if-changed
dart analyze --fatal-infos   # riverpod_lint·toonipet_lints(디자인 시스템 규칙) 플러그인 포함 (flutter analyze는 플러그인을 읽지 않음)
flutter test
(cd tool/toonipet_lints && dart test)   # 디자인 시스템 규칙 플러그인 테스트
```

- 생성 파일(`*.g.dart`, `*.freezed.dart`)은 커밋하지 않으므로 포맷 검사는 git이 추적하는 파일만 대상으로 한다.
- format 실패 시: `git ls-files -z '*.dart' | xargs -0 dart format` 으로 고친 뒤 결과를 사용자에게 알리고 계속 진행한다.
- analyze/test 실패 시: 멈추고 보고한다 (임의로 코드를 고치지 않는다).
- `dart analyze`가 `analysis_options.yaml`을 자동 수정할 수 있으니 검증 후 `git status`를 다시 확인한다.

## 4. 품질 게이트 (Claude 독립 리뷰 · UI 대조)

로컬 검증을 통과한 직후, 커밋·푸시 전에 아래 단계를 순서대로 실행한다.

**리뷰 범위 (두 검증 공통):** 1단계에서 fetch한 `origin/main`과의 분기 지점이 기준이고, 아직 커밋 전인 새 파일도 빠뜨리지 않는다.
- 커밋된 변경: `git diff origin/main...HEAD`
- 커밋 안 된 변경: `git diff HEAD`
- 새 파일(untracked): `git ls-files --others --exclude-standard`

### 4-1. 검증 (Claude 독립 리뷰 + 조건부 UI 대조)
- 리뷰 범위의 파일에 `lib/core/theme/`, `lib/core/components/`, `lib/features/**/presentation/`, `widgetbook/`이 포함되어 있으면 `.claude/skills/ui-verify/SKILL.md` 절차에 따라 `docs/figma/` PNG와 1:1 대조하고 `PASS / DIFF / 확인불가` 표를 만든다.
- `.claude/agents/code-reviewer.md` (`code-reviewer` 서브에이전트)를 호출해 리뷰 범위 전체를 독립 컨텍스트로 심사한다.

### 4-2. 로컬 상세 리포트 저장 (`docs/reviews/`) 및 게이트 판정
- **통과 여부와 관계없이** `docs/review-template.md` 형식(메타 정보 + 종합 요약 + Part 1)에 맞춰 `docs/reviews/YYYY-MM-DD_<브랜치명-슬래시는-하이픈으로>.md`에 저장한다 (`docs/reviews/`는 `.gitignore` 대상이라 커밋에 포함되지 않는다):
  - 메타 정보 (일시, 브랜치, 커밋 범위, 참조한 `docs/figma/` PNG 파일명 및 수정일). `Part 1 기준 HEAD`는 6단계에서 채운다.
  - UI 검증 표 (`PASS / DIFF / 확인불가`) — UI 변경이 없으면 `N/A`
  - `code-reviewer` 상세 검증 근거표 및 지적 사항
  - Part 2(2차 교차 검증)는 `미실행` 상태로 남겨 두어 추후 Antigravity `cross-review` 실행 시 그대로 덧붙일 수 있게 한다.
- **게이트 판정:**
  - **필수 수정 사항(Blocking) 또는 미해결 구현 오차(`DIFF`)**가 1건 이상 발견되면 **즉시 중단**하고 요약과 저장된 리포트 경로(`docs/reviews/...`)를 사용자에게 보고한다.
  - 모두 통과하면 채팅에 핵심 요약과 저장된 리뷰 문서 경로(`docs/reviews/...`)를 알리고 다음 단계로 진행한다.

## 5. 남은 변경 커밋

- 커밋 안 된 변경이 없으면 이 단계는 건너뛴다. (`docs/reviews/`, `docs/figma/`, `docs/review-template.md`는 `.gitignore` 제외 대상이므로 포함되지 않는다.)
- `git add -A` 후 `git diff --cached --stat`으로 포함 파일을 확인한다.
- 커밋 메시지: `<type>: <한국어 요약>` 형식 (`feat`, `fix`, `refactor`, `chore`, `test`, `docs`). 이번에 남은 변경 내용만 쓴다.
- 이 단계가 끝나면 브랜치의 모든 변경이 로컬에 커밋되어 `origin/main...HEAD`로 정리된 상태가 된다.

## 6. push 직전 정지 게이트 (선택적 Antigravity 교차검증 구간)

`git push`를 실행하기 직전에 **반드시 한 번 멈춘다**. 멈추기 전에 현재 `git rev-parse HEAD` 값을 리포트 메타 정보의 `Part 1 기준 HEAD`에 기록하고(5단계 커밋까지 끝난 상태의 HEAD), 1차 검증 요약과 리포트 경로(`docs/reviews/...`), 그 HEAD 해시를 보여 준 뒤 사용자 입력을 기다린다.

안내 문구 예시:
- **바로 진행 (예: Enter / "진행"):** 즉시 7단계(`git push` → PR 생성 → CI → 머지 확인)로 이어간다. (가벼운 작업용)
- **교차 검증 후 진행 (대기):** 이 정지 상태에서 Antigravity의 `cross-review` 스킬로 `docs/reviews/`의 Part 1과 `origin/main...HEAD` 전체 diff를 2차 교차 검증(Part 2 저장)한다. 수정 사항이 있으면 로컬에서 수정·커밋한 뒤 이 대화로 돌아와 진행을 지시한다.

**재개 시 안전 확인:**
- 사용자가 재개를 지시하면 `git status --short`와 `git rev-parse HEAD`를 확인한다.
- 미커밋 변경이 있으면 다시 묻지 않고 5단계 규칙으로 커밋한다 (민감 파일이 섞여 있으면 1단계 규칙대로 멈춘다).
- 현재 `HEAD`가 리포트의 `Part 1 기준 HEAD`와 같으면 추가 검증 없이 바로 7단계로 진행한다.
- 다르면(대기 중 수정 커밋 추가) **정지 이후 변경분만** 다시 검증한다. 범위: `git diff <Part 1 기준 HEAD>..HEAD`, `git log --oneline <Part 1 기준 HEAD>..HEAD`
  1. 3단계 로컬 검증 전체(build_runner·플러그인 `pub get`·포맷·`dart analyze --fatal-infos`·`flutter test`·플러그인 `dart test`)를 다시 실행한다. 실패하면 멈춘다.
  2. 변경분에 UI 경로(4-1과 같은 기준)가 있으면 그 파일만 `/ui-verify`로 다시 대조한다.
  3. `code-reviewer`를 변경분 범위로 다시 호출한다. 직전 Part 1 지적 사항과 (있으면) Part 2 지적 사항을 함께 넘겨, 수정이 지적을 해결했는지와 새 문제가 생겼는지를 심사하게 한다.
  4. 결과를 리포트 Part 1에 `재검증 (<기준 해시>..<새 HEAD>)` 항목으로 덧붙이고, 종합 요약의 1차 행을 갱신한다. Part 2는 건드리지 않는다.
  5. 게이트 판정은 4-2와 같다. 필수 수정·`DIFF`가 있으면 멈추고 보고한다. 없으면 `Part 1 기준 HEAD`를 새 HEAD로 갱신하고 다시 정지하지 않고 7단계로 진행한다.

## 7. push & PR

```bash
git push -u origin <브랜치>
gh pr create --base main --title "<PR 제목>" --body "<PR 본문>"
```

- **PR 제목 = main에 남는 머지 커밋 메시지**다 (9단계에서 `--subject`로 지정). 마지막 커밋이 아니라 브랜치 전체를 대표하도록 `<type>: <기능 요약>`으로 쓴다 (예: `feat: 카카오 소셜 로그인`). 연결된 이슈가 있으면 이슈 제목을 기준으로 하고, `$ARGUMENTS`가 있으면 그것을 쓴다.
- PR 본문은 `.github/pull_request_template.md` 형식을 따르며, `git log --oneline origin/main..HEAD`의 커밋 요약과 관련 이슈(`Closes #<번호>`)를 넣는다. UI·컴포넌트 변경이 있으면 4단계의 UI 검증 표(`PASS / DIFF / 확인불가` + PNG 수정일)도 PR 본문에 첨부한다.
- 해당 브랜치의 PR이 이미 열려 있으면(`gh pr view`) 새로 만들지 않고 push만 한다.
- 브랜치 이름이 `-<숫자>`로 끝나면(`/start`가 붙인 이슈 번호, 예: `fix/token-refresh-loop-12`) `gh issue view <숫자>`로 열린 이슈인지 확인한 뒤 `Closes #<숫자>`를 자동으로 넣는다.

## 8. CI 확인

```bash
gh pr checks --watch --fail-fast
```

- 실패하면 **머지하지 않고** 멈춘다. `gh run view --log-failed`로 실패 로그를 확인해 원인을 보고한다.
- 체크가 하나도 등록되지 않으면(워크플로 미트리거) 그 사실을 알리고 머지 여부를 사용자에게 묻는다.

## 9. 머지

```bash
gh pr merge <PR번호> --merge --delete-branch --subject "<PR 제목> (#<PR번호>)"
```

- **merge commit 방식을 쓴다.** 브랜치의 작업 커밋이 그대로 main에 들어가 기여 그래프(잔디)에 커밋 작성일마다 반영되고, 머지 커밋으로 PR 경계가 구분된다. 그래서 `/commit` 메시지 하나하나가 main 기록에 남는다는 점을 전제로 한다.
- **`--subject`를 반드시 넘긴다.** 지정하지 않으면 GitHub 기본값(`Merge pull request #N from ...`)이 머지 커밋 제목이 된다.
- 머지 후 `git log -1 --oneline origin/main`으로 main에 남은 메시지가 `<PR 제목> (#<PR번호>)`인지 확인한다.

## 10. 로컬 main 최신화

```bash
git switch main
git pull --ff-only
```

- `gh pr merge --delete-branch`는 보통 로컬·원격 브랜치를 모두 지운다. 로컬 브랜치가 남아 있으면 `git pull` 후 `git branch -d <브랜치>`로 지운다 (merge commit이라 머지된 브랜치로 인식된다).

## 11. 결과 보고

브랜치명, 포함된 커밋 수, 로컬 리뷰 리포트 경로(`docs/reviews/...`), PR 링크, CI 결과, 머지 여부, 현재 main 최신 커밋을 짧게 정리해 보고한다.
