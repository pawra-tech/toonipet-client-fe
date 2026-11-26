---
name: issue
description: 작업 설명을 받아 .github/ISSUE_TEMPLATE 양식에 맞춘 GitHub 이슈를 생성하고, 이어서 /start 로 브랜치를 만들 수 있게 안내한다. 사용자가 /issue 로 직접 호출할 때만 사용.
argument-hint: "<feat|fix|refactor|chore> <작업 설명>"
disable-model-invocation: true
---

# /issue — 이슈 등록

인자: `$ARGUMENTS`
예: `/issue feat 카카오 로그인`, `/issue fix 로그아웃 후 이전 화면으로 돌아가짐`

## 1. 인자 해석

- 첫 단어 = 타입 (`feat`, `fix`, `refactor`, `chore`). 없거나 다르면 설명을 보고 가장 맞는 타입을 고르고 그 선택을 알린다.
- 나머지 = 작업 설명. 비어 있으면 무엇에 대한 이슈인지 묻는다.

## 2. 템플릿 선택

| 타입 | 템플릿 | 제목 접두사 | 라벨 |
|---|---|---|---|
| `feat` | `.github/ISSUE_TEMPLATE/feature.md` | `[feat] ` | `enhancement` |
| `fix` | `.github/ISSUE_TEMPLATE/bug.md` | `[fix] ` | `bug` |
| `refactor` / `chore` | `.github/ISSUE_TEMPLATE/task.md` | `[refactor] ` / `[chore] ` | 없음 |

해당 템플릿 파일을 읽어 섹션 구조(frontmatter 제외)를 그대로 따른다.

## 3. 본문 작성

- 사용자가 준 설명과, 필요하면 관련 코드(`lib/`)를 가볍게 살펴본 내용으로 각 섹션을 채운다.
- **추측으로 사실을 지어내지 않는다.** 모르는 칸(재현 환경, 디자인 링크, API 스펙 등)은 템플릿의 `<!-- -->` 안내 주석을 남겨 두거나 비워 둔다.
- `작업 내용`은 CLAUDE.md의 계층 구조(presentation / domain / data)에 맞춰 3~6개의 체크박스로 나눈다. 너무 잘게 쪼개지 않는다.
- 제목: `<접두사><한국어 요약>` (예: `[feat] 카카오 소셜 로그인`). 50자 이내.

## 4. 생성

본문을 임시 파일(스크래치패드)에 쓰고:

```bash
gh issue create --title "<제목>" --body-file <임시파일> [--label <라벨>]
```

- 라벨이 없는 타입은 `--label`을 생략한다. 저장소에 없는 라벨을 새로 만들지 않는다.
- 비슷한 열린 이슈가 있는지 `gh issue list --search "<핵심 키워드>" --state open`으로 먼저 확인하고, 있으면 생성 전에 사용자에게 알린다.

## 5. 결과 보고

이슈 번호, 제목, 링크를 알리고 다음 단계를 안내한다:

```
/start <타입> <작업 설명> #<이슈번호>
```

`/ship` 시 PR 본문에 `Closes #<이슈번호>`가 들어가면 머지할 때 이슈가 자동으로 닫힌다.
