"""Thu nho anh de XEM an toan (khong dung de nop store).

Lan truoc AI bi loi vi mo anh qua lon (> 3000 px) bang cong cu xem anh.
Script nay doc anh, thu nho sao cho canh dai nhat <= 1600 px, ghi ban sao vao
mot thu muc rieng ngoai du an, roi in duong dan ban sao. Chi mo ban sao de xem.

Dung:
    python -X utf8 tool/view_safe.py <anh hoac mau glob> [...]
    python -X utf8 tool/view_safe.py docs/app-store/screenshots/1290x2796/vi/*.png
Tuy chon:
    --max N      canh dai nhat toi da (mac dinh 1600)
    --out DIR    thu muc ghi ban sao (mac dinh D:\\WORK\\AI\\tools\\tmp\\view-safe,
                 NGOAI repo; khong bao gio dat trong repo)

Khong bao gio sua hay xoa anh goc. Chi doc phan dau file de lay kich thuoc.
"""

from __future__ import annotations

import argparse
import glob
import hashlib
import os
import sys

from PIL import Image

DEFAULT_OUT = r'D:\WORK\AI\tools\tmp\view-safe'
HARD_LIMIT = 3000  # gioi han cua cong cu xem anh khi co nhieu anh


def safe_name(path: str) -> str:
    """Ten ban sao: ten goc + 6 ky tu bam cua duong dan day du (tranh trung)."""
    h = hashlib.sha1(os.path.abspath(path).encode('utf-8')).hexdigest()[:6]
    stem, _ = os.path.splitext(os.path.basename(path))
    return f'{stem}_{h}.png'


def shrink(path: str, out_dir: str, max_side: int) -> tuple[str, tuple[int, int], tuple[int, int]]:
    with Image.open(path) as im:
        im.load()
        src_size = im.size
        rgb = im.convert('RGB')
    w, h = rgb.size
    scale = min(1.0, max_side / max(w, h))
    if scale < 1.0:
        rgb = rgb.resize((max(1, round(w * scale)), max(1, round(h * scale))), Image.LANCZOS)
    dst = os.path.join(out_dir, safe_name(path))
    rgb.save(dst, optimize=True)
    return dst, src_size, rgb.size


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('patterns', nargs='+')
    ap.add_argument('--max', type=int, default=1600)
    ap.add_argument('--out', default=DEFAULT_OUT)
    args = ap.parse_args()

    if args.max > 2000:
        print(f'CANH BAO: --max {args.max} qua lon, dung 2000 tro xuong.')
        args.max = 2000
    os.makedirs(args.out, exist_ok=True)

    files: list[str] = []
    for p in args.patterns:
        found = sorted(glob.glob(p))
        files.extend(found if found else ([p] if os.path.exists(p) else []))
    if not files:
        print('KHONG THAY ANH NAO.')
        return 1

    bad = 0
    for f in files:
        try:
            dst, before, after = shrink(f, args.out, args.max)
        except Exception as e:  # file hong hoac khong phai anh
            print(f'LOI  {f}: {e}')
            bad += 1
            continue
        flag = ' (da thu nho)' if before != after else ''
        print(f'{before[0]}x{before[1]} -> {after[0]}x{after[1]}{flag}')
        print(f'  MO FILE NAY: {dst}')
        if max(after) > HARD_LIMIT:
            print('  CANH BAO: van qua lon, DUNG mo.')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
