"""Tách bộ linh vật (ảnh nhiều tư thế, nền trong suốt) thành từng ảnh riêng.

Chạy: python tool/mockup/split_mascot.py <ảnh nguồn> <thư mục đích>
Các tư thế được đánh số theo hàng trên xuống, trái sang phải: 1.png, 2.png...
Các mảnh nhỏ (trái tim, tia sáng, sách rời) được gộp vào tư thế gần nhất.
"""
import os
import sys
from collections import deque

from PIL import Image

STEP = 4          # gom 4x4 điểm ảnh thành một ô để tìm nhanh hơn
ALPHA_MIN = 24    # điểm có độ mờ thấp hơn mức này coi như trong suốt
PAD = 12          # lề quanh mỗi tư thế khi cắt


def components(alpha, w, h):
    gw, gh = (w + STEP - 1) // STEP, (h + STEP - 1) // STEP
    grid = [[False] * gw for _ in range(gh)]
    px = alpha.load()
    for gy in range(gh):
        for gx in range(gw):
            x0, y0 = gx * STEP, gy * STEP
            hit = False
            for y in range(y0, min(y0 + STEP, h), 2):
                for x in range(x0, min(x0 + STEP, w), 2):
                    if px[x, y] >= ALPHA_MIN:
                        hit = True
                        break
                if hit:
                    break
            grid[gy][gx] = hit
    seen = [[False] * gw for _ in range(gh)]
    out = []
    for gy in range(gh):
        for gx in range(gw):
            if not grid[gy][gx] or seen[gy][gx]:
                continue
            q = deque([(gx, gy)])
            seen[gy][gx] = True
            minx = maxx = gx
            miny = maxy = gy
            n = 0
            cells = []
            while q:
                cx, cy = q.popleft()
                n += 1
                cells.append((cx, cy))
                minx, maxx = min(minx, cx), max(maxx, cx)
                miny, maxy = min(miny, cy), max(maxy, cy)
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < gw and 0 <= ny < gh and grid[ny][nx] and not seen[ny][nx]:
                            seen[ny][nx] = True
                            q.append((nx, ny))
            out.append({
                'box': [minx * STEP, miny * STEP, (maxx + 1) * STEP, (maxy + 1) * STEP],
                'area': n,
                'cells': cells,
            })
    return out


def merge_small(comps):
    big_area = max(c['area'] for c in comps)
    big = [c for c in comps if c['area'] >= big_area * 0.12]
    small = [c for c in comps if c['area'] < big_area * 0.12]
    for s in small:
        sx = (s['box'][0] + s['box'][2]) / 2
        sy = (s['box'][1] + s['box'][3]) / 2

        def dist(b):
            bx = min(max(sx, b['box'][0]), b['box'][2])
            by = min(max(sy, b['box'][1]), b['box'][3])
            return (bx - sx) ** 2 + (by - sy) ** 2

        target = min(big, key=dist)
        tb = target['box']
        target['box'] = [min(tb[0], s['box'][0]), min(tb[1], s['box'][1]),
                         max(tb[2], s['box'][2]), max(tb[3], s['box'][3])]
        target['cells'] = target['cells'] + s['cells']
    return big


def order(comps):
    comps.sort(key=lambda c: (c['box'][1] + c['box'][3]) / 2)
    rows, cur = [], [comps[0]]
    for c in comps[1:]:
        prev_mid = sum((p['box'][1] + p['box'][3]) / 2 for p in cur) / len(cur)
        if abs((c['box'][1] + c['box'][3]) / 2 - prev_mid) < 160:
            cur.append(c)
        else:
            rows.append(cur)
            cur = [c]
    rows.append(cur)
    result = []
    for r in rows:
        result.extend(sorted(r, key=lambda c: c['box'][0]))
    return result


def main(src, dst):
    im = Image.open(src).convert('RGBA')
    w, h = im.size
    comps = order(merge_small(components(im.getchannel('A'), w, h)))
    os.makedirs(dst, exist_ok=True)
    for i, c in enumerate(comps, 1):
        x0, y0, x1, y1 = c['box']
        box = (max(0, x0 - PAD), max(0, y0 - PAD), min(w, x1 + PAD), min(h, y1 + PAD))
        # Chỉ giữ điểm ảnh thuộc tư thế này; mẩu của tư thế bên cạnh bị xóa.
        keep = Image.new('L', (w, h), 0)
        kp = keep.load()
        for cx, cy in c['cells']:
            for dy in range(-1, STEP + 1):
                for dx in range(-1, STEP + 1):
                    x, y = cx * STEP + dx, cy * STEP + dy
                    if 0 <= x < w and 0 <= y < h:
                        kp[x, y] = 255
        piece = im.copy()
        alpha = piece.getchannel('A')
        piece.putalpha(Image.composite(alpha, Image.new('L', (w, h), 0), keep))
        crop = piece.crop(box)
        crop.save(os.path.join(dst, f'{i}.png'))
        print(f'{i}.png  {crop.size[0]}x{crop.size[1]}  at {box}')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
