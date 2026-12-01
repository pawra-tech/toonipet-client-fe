---
name: start
description: 새 작업을 시작할 때 로컬 main을 최신화하고 규칙에 맞는 작업 브랜치를 생성한다. 사용자가 /start 로 직접 호출할 때만 사용.
argument-hint: "<feat|fix|refactor|chore> <작업 설명> [#이슈번호]"
disable-model-invocation: true
---

# /start — 작업 브랜치 시작

인자: `$ARGUMENTS`
예: `/start feat 카카오 로그인`, `/start fix 토큰 갱신 무한루프 #12`

## 1. 인자 해석

- 첫 단어 = 타입: `feat`, `fix`, `refactor`, `chore` 중 하나. 없거나 다르면 작업 설명을 보고 가장 맞는 타입을 고르고 그 선택을 알린다.
- 나머지 = 작업 설명. 비어 있으면 무엇을 할지 사용자에게 묻는다.
- `#숫자`가 있으면 이슈 번호로 인식한다. `gh issue view <번호>`로 제목을 확인해 설명이 부족할 때 참고한다.

## 2. 브랜치 이름 만들기

- 형식: `<타입>/<영어-kebab-case>` (CLAUDE.md 규칙). 한국어 설명은 의미가 드러나는 짧은 영어로 바꾼다.
  - `feat 카카오 로그인` → `feat/kakao-login`
  - `fix 토큰 갱신 무한루프` → `fix/token-refresh-loop`
- 이슈 번호가 있으면 끝에 붙인다: `fix/token-refresh-loop-12`
- 소문자·숫자·하이픈만 사용하고 3~4단어 이내로 짧게 유지한다.

## 3. 현재 상태 확인

```bash
git status --short
git branch --show-current
```

- **커밋 안 된 변경이 있으면 멈추고 사용자에게 묻는다:**
  - 현재 브랜치가 `main`이면: 이 변경을 새 브랜치로 그대로 가져갈지(main 최신화 없이 바로 `git switch -c`), 아니면 먼저 정리할지.
  - 다른 작업 브랜치면: 그 브랜치에 커밋/`/ship`을 먼저 할지, `git stash`로 보관할지.
  - 사용자 확인 없이 `git stash`, `git checkout -- .`, `git reset` 등으로 변경을 치우지 않는다.
- 같은 이름의 브랜치가 로컬/원격에 이미 있으면(`git branch -a --list '*<이름>'`) 알리고 그 브랜치로 전환할지 새 이름을 쓸지 묻는다.

## 4. main 최신화 후 브랜치 생성

```bash
git switch main
git pull --ff-only
git switch -c <브랜치>
git push -u origin <브랜치>
```

- `pull --ff-only`가 실패하면(로컬 main에 push 안 된 커밋 등) 멈추고 상황을 보고한다.
- 생성 직후 원격에 push해 upstream을 연결한다. 이후 `/commit --push`나 `git push`는 인자 없이 동작한다.
- push가 실패하면(네트워크·권한 등) 로컬 브랜치는 그대로 두고 실패 원인을 보고한다. 브랜치를 지우거나 다시 만들지 않는다.

## 5. 결과 보고

생성한 브랜치명, 원격 push 여부, 기준이 된 main 최신 커밋(`git log -1 --oneline main`), 연결된 이슈(있다면)를 한두 줄로 알린다. 작업이 끝나면 `/ship`으로 마무리하라고 안내한다.
