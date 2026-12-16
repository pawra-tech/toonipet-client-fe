---
name: commit
description: 작업 중간에 현재 변경사항을 검증하고 작업 브랜치에 커밋한다 (PR·머지는 하지 않음). 사용자가 /commit 으로 직접 호출할 때만 사용.
argument-hint: "[커밋 메시지 (선택)] [--push]"
disable-model-invocation: true
---

# /commit — 작업 중간 커밋

인자: `$ARGUMENTS`
예: `/commit`, `/commit feat: AuthRepository 카카오 로그인 구현`, `/commit --push`

기능이 끝났을 때의 PR·머지는 `/pr`이 담당한다. 이 스킬은 **커밋(과 선택적 push)까지만** 한다.

## 1. 상태 확인

```bash
git branch --show-current
git status --short
git diff --stat
```

- 변경사항이 없으면 "커밋할 변경이 없다"고 알리고 종료한다.
- **현재 브랜치가 `main`이면 커밋하지 않는다.** 변경 내용에 맞는 브랜치 이름(`feat/`, `fix/`, `refactor/`, `chore/` + 영어 kebab-case)을 제안하고, 사용자가 동의하면 `git switch -c <브랜치>`로 변경을 그대로 옮긴 뒤 진행한다.
- 민감 파일(`.env*`, `env/*.json`, `*.jks`, `*.keystore`, `key.properties`, `local.properties`, `google-services.json`, `GoogleService-Info.plist` 등)이나 토큰·키 문자열이 포함되면 멈추고 확인한다.

## 2. 검증

```bash
dart run build_runner build --delete-conflicting-outputs   # pubspec.yaml에 build_runner가 있을 때만
git ls-files -z '*.dart' | xargs -0 dart format
dart analyze --fatal-infos   # riverpod_lint 플러그인 포함 (flutter analyze는 플러그인을 읽지 않음)
flutter test
```

- 생성 파일(`*.g.dart`, `*.freezed.dart`)은 커밋하지 않으므로 포맷은 git이 추적하는 파일에만 적용한다. 포맷은 자동으로 맞추고, 바뀐 파일이 있으면 알린다.
- analyze/test 실패 시 멈추고 보고한다. 사용자가 "실패해도 일단 커밋"을 명시하면 진행하되 커밋 메시지 본문에 `WIP: 테스트 실패 상태`를 남긴다. 이 커밋도 main에 남으므로 `/pr` 전에 반드시 고친 커밋을 이어서 쌓는다.
- `dart analyze`가 `analysis_options.yaml`을 자동 수정할 수 있으니 검증 후 `git status`를 다시 확인한다.

## 3. 커밋

- 서로 무관한 변경(예: 기능 코드 + 관련 없는 설정 수정)이 섞여 있으면 나눠서 커밋할지 사용자에게 제안한다.
- `git add -A` 후 `git diff --cached --stat`으로 포함 파일을 확인한다.
- 메시지: `<type>: <한국어 요약>` (`feat`, `fix`, `refactor`, `chore`, `test`, `docs`). 이번 커밋에서 바뀐 내용만 구체적으로 쓴다 (예: `feat: 로그인 화면에 카카오 버튼 연결`).
- `/pr`이 merge commit 방식이라 이 커밋 메시지가 main 기록에 그대로 남는다. 의미 없는 메시지(`수정`, `wip` 등)는 쓰지 않는다.
- `$ARGUMENTS`에 메시지가 있으면 그대로 사용한다.

## 4. push (선택)

- `$ARGUMENTS`에 `--push`가 있을 때만 `git push -u origin <브랜치>`로 push한다. 원격 백업 용도이며 PR은 만들지 않는다.
- 이미 이 브랜치의 PR이 열려 있다면 push하면 CI가 다시 돈다는 점을 알린다.

## 5. 결과 보고

커밋 해시·메시지, 이 브랜치의 누적 커밋 수(`git log --oneline origin/main..HEAD`), push 여부를 짧게 알린다. 기능이 끝났으면 `/pr`로 마무리하라고 안내한다.
