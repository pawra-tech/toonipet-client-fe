"""디자인 시스템 규칙 정적 검사 (CI와 /pr 로컬 검증에서 함께 실행).

- lib/core/theme/ 밖에서 AppPalette 직접 참조 금지 (AppColors 사용)
- Flutter 기본 Icon(Icons.*) 사용 금지 (AppIcon 사용)

주석·문자열 안의 설명 문구로 인한 오탐을 막기 위해 둘 다 공백으로 지운 뒤 검사한다.
트레일링 콤마 포맷으로 `Icon(` 과 `Icons.` 가 다른 줄에 있어도 잡도록 파일 전체를 대상으로 매칭한다.
"""

import pathlib
import re
import sys

SCAN_ROOTS = ('lib', 'widgetbook')
THEME_DIR = 'lib/core/theme/'

PALETTE_PATTERN = re.compile(r'\bAppPalette\b')
ICON_PATTERN = re.compile(r'\bIcon\s*\(\s*Icons\.')


def _blank(text: str) -> str:
    """줄 번호가 유지되도록 줄바꿈만 남기고 나머지를 공백으로 바꾼다."""
    return ''.join('\n' if ch == '\n' else ' ' for ch in text)


def strip_comments_and_strings(source: str) -> str:
    out = []
    i = 0
    n = len(source)
    while i < n:
        if source.startswith('//', i):
            end = source.find('\n', i)
            end = n if end == -1 else end
            out.append(_blank(source[i:end]))
            i = end
        elif source.startswith('/*', i):
            # Dart 블록 주석은 중첩될 수 있다.
            depth = 0
            j = i
            while j < n:
                if source.startswith('/*', j):
                    depth += 1
                    j += 2
                elif source.startswith('*/', j):
                    depth -= 1
                    j += 2
                    if depth == 0:
                        break
                else:
                    j += 1
            out.append(_blank(source[i:j]))
            i = j
        elif source[i] in ('"', "'") or (
            source[i] == 'r' and i + 1 < n and source[i + 1] in ('"', "'")
            and (i == 0 or not (source[i - 1].isalnum() or source[i - 1] == '_'))
        ):
            start = i
            raw = source[i] == 'r'
            if raw:
                i += 1
            quote = source[i] * 3 if source.startswith(source[i] * 3, i) else source[i]
            j = i + len(quote)
            while j < n:
                if not raw and source[j] == '\\':
                    j += 2
                    continue
                if source.startswith(quote, j):
                    j += len(quote)
                    break
                if len(quote) == 1 and source[j] == '\n':
                    break
                j += 1
            out.append(_blank(source[start:j]))
            i = j
        else:
            out.append(source[i])
            i += 1
    return ''.join(out)


def check_file(path: pathlib.Path) -> list[str]:
    posix = path.as_posix()
    code = strip_comments_and_strings(path.read_text(encoding='utf-8'))
    errors = []

    def line_of(offset: int) -> int:
        return code.count('\n', 0, offset) + 1

    if not posix.startswith(THEME_DIR):
        for match in PALETTE_PATTERN.finditer(code):
            errors.append(
                f'{posix}:{line_of(match.start())}: '
                'AppPalette 직접 사용 금지 (AppColors 사용)',
            )
    for match in ICON_PATTERN.finditer(code):
        errors.append(
            f'{posix}:{line_of(match.start())}: '
            'Flutter 기본 Icon(Icons.*) 대신 AppIcon 사용',
        )
    return errors


def main() -> int:
    errors = []
    for root in SCAN_ROOTS:
        for path in sorted(pathlib.Path(root).rglob('*.dart')):
            if path.name.endswith(('.g.dart', '.freezed.dart')):
                continue
            errors.extend(check_file(path))
    if errors:
        print('\n'.join(errors), file=sys.stderr)
        return 1
    print('Design system checks passed.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
