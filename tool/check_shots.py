"""Kiem tra anh chup co that su ve ra noi dung, khong phai trang trong.

Anh golden co the dung kich thuoc ma van trang tron neu man hinh khong kip ve.
Script nay doi chieu ba thu:
  - so mau khac nhau: trang tron thi rat it
  - ty le diem anh khong phai mau nen: qua thap la man hinh rong
  - khong co vung soc vang/den cua loi tran khung (overflow) cua Flutter

Dung:  python tool/check_shots.py
"""

from __future__ import annotations

import glob
import io
import os
import sys

from PIL import Image

# Thu muc anh tho. Bien moi truong STORE_SHOTS_RAW (cung cach
# make_store_shots.py) cho phep doc anh tho nam NGOAI repo, dung khi anh so 1
# co khuon mat that lam avatar. Mac dinh giu nhu cu.
RAW = os.environ.get('STORE_SHOTS_RAW') or 'tool/screenshots/raw'

# Soc canh bao tran khung cua Flutter la vang gat tren den.
OVERFLOW_YELLOW = (255, 255, 0)


def close(a: tuple[int, int, int], b: tuple[int, int, int], tol: int = 18) -> bool:
    return all(abs(a[i] - b[i]) <= tol for i in range(3))


def main() -> int:
    files = sorted(glob.glob(os.path.join(RAW, '*.png')))
    if not files:
        print('KHONG CO anh nao trong ' + RAW)
        return 1

    lines: list[str] = []
    bad = 0

    for path in files:
        im = Image.open(path).convert('RGB')
        small = im.resize((160, 320), Image.LANCZOS)
        px = list(small.getdata())

        colors = len(set(px))

        # Dem so DONG co chi tiet, thay vi do ty le diem khac mau nen.
        #
        # Cach do "khac mau nen" cham diem sai voi thiet ke nhe mau: man hinh
        # chon giao dien xep cac dong tren the sang, mau the gan nhu mau nen,
        # nen bi coi la trang du ve dung 14 dong. Do do chuyen sang do DO
        # TUONG PHAN trong tung dong: dong nao co chu hay hinh thi muc xam dao
        # dong manh.
        gray = small.convert('L')
        gpx = gray.load()
        rows_with_detail = 0
        for y in range(gray.height):
            row = [gpx[x, y] for x in range(gray.width)]
            if max(row) - min(row) > 28:
                rows_with_detail += 1
        detail = rows_with_detail / gray.height

        # Tim soc vang cua loi tran khung tren anh goc.
        overflow = sum(
            1 for p in im.resize((200, 400), Image.LANCZOS).getdata()
            if close(p, OVERFLOW_YELLOW, tol=30)
        )

        problems = []
        if colors < 200:
            problems.append(f'qua it mau ({colors})')
        # Nguong 10%: chi bat anh THAT SU khong ve duoc. Dat cao hon se bao
        # sai cho nhung man hinh danh sach thua cho trong, nhu man hinh chon
        # giao dien (da xem bang mat: ve dung 14 dong).
        if detail < 0.10:
            problems.append(f'gan nhu trong ({detail:.0%} dong co chi tiet)')
        if overflow > 20:
            problems.append(f'co soc tran khung ({overflow} diem)')

        status = 'OK  ' if not problems else 'LOI '
        if problems:
            bad += 1
        lines.append(
            f'{status}{os.path.basename(path):30} '
            f'mau={colors:5} chitiet={detail:4.0%} '
            + ('; '.join(problems))
        )

    report = '\n'.join(lines)
    with io.open('tool/screenshots/check.txt', 'w', encoding='utf-8') as fh:
        fh.write(report + f'\n\nTong {len(files)} anh, loi {bad}.\n')

    print(f'Tong {len(files)} anh, loi {bad}. Chi tiet: tool/screenshots/check.txt')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
