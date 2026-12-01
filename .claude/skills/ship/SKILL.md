---
name: ship
description: 기능(이슈) 작업이 끝났을 때 남은 변경 커밋 → push → PR 생성 → CI 확인 → merge commit 머지 → 로컬 main 최신화까지 진행한다. 작업 중간 커밋은 /commit 이 담당. 사용자가 /ship 으로 직접 호출할 때만 사용.
argument-hint: "[PR 제목 (선택)]"
disable-model-invocation: true
---

# /ship — 기능 마무리: PR부터 로컬 main 최신화까지

인자: `$ARGUMENTS` (비어 있으면 브랜치 전체 변경을 보고 PR 제목을 직접 작성)

**브랜치의 기능이 완성됐을 때만** 사용한다. 작업 중간 저장은 `/commit`을 쓴다. `/ship`을 실행하면 머지까지 진행되므로, 브랜치 상태가 아직 미완성으로 보이면(커밋 메시지·본문에 `WIP`가 있거나 이슈의 작업 내용 체크리스트가 대부분 남아 있는 경우 등) 진행 전에 사용자에게 확인한다.

아래 단계를 순서대로 진행한다. **어느 단계든 실패하면 즉시 멈추고** 원인과 출력을 사용자에게 보고한다. 실패를 우회하기 위해 `--no-verify`, `--force`, 체크 무시 머지(`--admin`) 등을 쓰지 않는다.

## 1. 사전 확인

- `git status --short`, `git branch --show-current`, `git diff --stat`, `git log --oneline main..HEAD`로 현재 상태와 브랜치 누적 커밋을 파악한다.
- 커밋 안 된 변경도 없고 main 대비 커밋도 없으면 "배포할 변경이 없다"고 알리고 종료한다.
- 스테이징 대상에 민감 파일(`.env*`, `env/*.json`, `*.jks`, `*.keystore`, `key.properties`, `local.properties`, `GoogleService-Info.plist`, `google-services.json` 등)이나 토큰·키 문자열이 있으면 **멈추고 사용자에게 확인**한다.

## 2. 브랜치

- 현재 브랜치가 `main`이면 변경 내용에 맞춰 새 브랜치를 만든다: `feat/<기능명>`, `fix/<버그명>`, `refactor/<대상>`, `chore/<설정-또는-문서>` (CLAUDE.md 규칙).
- 이미 작업 브랜치라면 그대로 사용한다.

## 3. 로컬 검증 (CI와 동일)

```bash
dart run build_runner build --delete-conflicting-outputs   # pubspec.yaml에 build_runner가 있을 때만
git ls-files -z '*.dart' | xargs -0 dart format --output=none --set-exit-if-changed
flutter analyze
flutter test
```

- 생성 파일(`*.g.dart`, `*.freezed.dart`)은 커밋하지 않으므로 포맷 검사는 git이 추적하는 파일만 대상으로 한다.
- format 실패 시: `git ls-files -z '*.dart' | xargs -0 dart format` 으로 고친 뒤 결과를 사용자에게 알리고 계속 진행한다.
- analyze/test 실패 시: 멈추고 보고한다 (임의로 코드를 고치지 않는다).
- `flutter analyze`가 `analysis_options.yaml`을 자동 수정할 수 있으니 검증 후 `git status`를 다시 확인한다.

## 4. 남은 변경 커밋

- 커밋 안 된 변경이 없으면 이 단계는 건너뛴다.
- `git add -A` 후 `git diff --cached --stat`으로 포함 파일을 확인한다.
- 커밋 메시지: `<type>: <한국어 요약>` 형식 (`feat`, `fix`, `refactor`, `chore`, `test`, `docs`). 이번에 남은 변경 내용만 쓴다.

## 5. push & PR

```bash
git push -u origin <브랜치>
gh pr create --base main --title "<PR 제목>" --body "<변경 요약 목록>"
```

- **PR 제목 = main에 남는 머지 커밋 메시지**다 (7단계에서 `--subject`로 지정). 마지막 커밋이 아니라 브랜치 전체를 대표하도록 `<type>: <기능 요약>`으로 쓴다 (예: `feat: 카카오 소셜 로그인`). 연결된 이슈가 있으면 이슈 제목을 기준으로 하고, `$ARGUMENTS`가 있으면 그것을 쓴다.
- PR 본문의 변경 요약은 `git log --oneline main..HEAD`의 커밋들을 묶어 정리한다.
- 해당 브랜치의 PR이 이미 열려 있으면(`gh pr view`) 새로 만들지 않고 push만 한다.
- PR 본문에는 변경 요약과, 관련 이슈가 있으면 `Closes #번호`를 넣는다. 브랜치 이름이 `-<숫자>`로 끝나면(`/start`가 붙인 이슈 번호, 예: `fix/token-refresh-loop-12`) `gh issue view <숫자>`로 열린 이슈인지 확인한 뒤 `Closes #<숫자>`를 자동으로 넣는다.

## 6. CI 확인

```bash
gh pr checks --watch --fail-fast
```

- 실패하면 **머지하지 않고** 멈춘다. `gh run view --log-failed`로 실패 로그를 확인해 원인을 보고한다.
- 체크가 하나도 등록되지 않으면(워크플로 미트리거) 그 사실을 알리고 머지 여부를 사용자에게 묻는다.

## 7. 머지

```bash
gh pr merge <PR번호> --merge --delete-branch --subject "<PR 제목> (#<PR번호>)"
```

- **merge commit 방식을 쓴다.** 브랜치의 작업 커밋이 그대로 main에 들어가 기여 그래프(잔디)에 커밋 작성일마다 반영되고, 머지 커밋으로 PR 경계가 구분된다. 그래서 `/commit` 메시지 하나하나가 main 기록에 남는다는 점을 전제로 한다.
- **`--subject`를 반드시 넘긴다.** 지정하지 않으면 GitHub 기본값(`Merge pull request #N from ...`)이 머지 커밋 제목이 된다.
- 머지 후 `git log -1 --oneline origin/main`으로 main에 남은 메시지가 `<PR 제목> (#<PR번호>)`인지 확인한다.

## 8. 로컬 main 최신화

```bash
git switch main
git pull --ff-only
```

- `gh pr merge --delete-branch`는 보통 로컬·원격 브랜치를 모두 지운다. 로컬 브랜치가 남아 있으면 `git pull` 후 `git branch -d <브랜치>`로 지운다 (merge commit이라 머지된 브랜치로 인식된다).

## 9. 결과 보고

브랜치명, 포함된 커밋 수, PR 링크, CI 결과, 머지 여부, 현재 main 최신 커밋을 짧게 정리해 보고한다.
