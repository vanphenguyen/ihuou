"""Gom cac dong bi ngat trong ket qua `flutter analyze` thanh tung muc.

Ket qua cua flutter analyze bi ngat dong theo do rong terminal, nen grep thuong
chi bat duoc mot phan. Script nay gom lai roi loc ra:
  - danh sach khoa l10n con thieu
  - cac loi khac

Dung:  python tool/parse_analyze.py <file-ket-qua>
"""

from __future__ import annotations

import pathlib
import re
import sys

START = re.compile(r'^\s+(error|warning|info)\s+-\s')
MISSING_KEY = re.compile(
    r"The (?:getter|method) '([A-Za-z0-9_]+)' isn't defined for the type "
    r"'AppLocalizations'"
)


def entries(text: str) -> list[str]:
    out: list[str] = []
    for line in text.splitlines():
        if START.match(line):
            out.append(line.strip())
        elif out and line.strip() and not line.startswith('  '):
            # dong tiep cua muc truoc
            out[-1] += ' ' + line.strip()
    return out


def main() -> None:
    path = pathlib.Path(sys.argv[1])
    items = entries(path.read_text(encoding='utf-8', errors='replace'))

    keys: set[str] = set()
    others: list[str] = []
    for item in items:
        m = MISSING_KEY.search(item)
        if m:
            keys.add(m.group(1))
        elif item.startswith('  error') or item.startswith('  warning'):
            others.append(re.sub(r'\s+', ' ', item))

    print(f'=== THIEU {len(keys)} KHOA l10n ===')
    for k in sorted(keys):
        print(k)
    print(f'=== {len(others)} LOI/CANH BAO KHAC ===')
    for o in others:
        print(o)


if __name__ == '__main__':
    main()
