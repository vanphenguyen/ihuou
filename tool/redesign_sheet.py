"""Gộp ảnh duyệt giao diện thành một ảnh cho mỗi thẻ.

Chạy sau: flutter test tool/redesign_shots_test.dart --update-goldens
Kết quả: tool/redesign_out/sheet_<thẻ>.png (6 ảnh: 3 theme x sáng/tối).
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).parent / 'redesign_out'
THEMES = [('default', 'Little Forest'), ('bloom', 'Sweet Bloom'),
          ('explorer', 'Brave Explorer')]
MODES = [('light', 'Sáng'), ('dark', 'Tối')]
TABS = ['home', 'timetable', 'tasks', 'more', 'themes']
W, H = 590, 1278  # ảnh 1179x2556 thu nhỏ một nửa
PAD, TITLE = 30, 70


def font(size):
    for p in ['assets/fonts/Nunito-800.ttf', 'C:/Windows/Fonts/arialbd.ttf']:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def main():
    f = font(34)
    for tab in TABS:
        cols = [(tid, name, m, ml) for tid, name in THEMES for m, ml in MODES]
        sheet = Image.new('RGB', (PAD + len(cols) * (W + PAD),
                                  TITLE + H + PAD), '#ECE8E2')
        d = ImageDraw.Draw(sheet)
        for i, (tid, name, m, ml) in enumerate(cols):
            src = OUT / f'{tab}_{tid}_{m}.png'
            x = PAD + i * (W + PAD)
            d.text((x, 18), f'{name} · {ml}', fill='#222222', font=f)
            if src.exists():
                img = Image.open(src).convert('RGB').resize((W, H))
                sheet.paste(img, (x, TITLE))
        dest = OUT / f'sheet_{tab}.png'
        sheet.save(dest)
        print(dest)


if __name__ == '__main__':
    main()
