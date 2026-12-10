"""Dong khung anh gioi thieu cho App Store.

Moi anh gom: mot cau tieu de o tren, man hinh app nam trong khung may (co
Dynamic Island, thanh trang thai 9:41, vach home), tren nen chuyen mau xanh
ngoc cua thuong hieu iHuou.

Dau vao : tool/screenshots/raw/{iphone,ipad}-<lang>-<n>-<ten>.png, tao boi
          flutter test tool/screenshots_test.dart --update-goldens
          flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
Dau ra  : docs/app-store/screenshots/<WxH>/<lang>/<n>.png, he mau RGB, khong
          kenh trong suot (App Store Connect tu choi anh co kenh alpha).

Chay tu thu muc goc project:  python tool/make_store_shots.py
"""

from __future__ import annotations

import glob
import os
import pathlib

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
# Mac dinh: anh tho trong tool/screenshots/raw (da bi .gitignore), anh dich
# trong docs/app-store/screenshots (duoc theo doi). Hai bien moi truong cho
# phep ghi ra NGOAI repo, dung khi thu ban anh co khuon mat that lam avatar:
#   STORE_SHOTS_RAW=<thu muc anh tho>  STORE_SHOTS_OUT=<thu muc dich>
_raw_env = os.environ.get('STORE_SHOTS_RAW')
_out_env = os.environ.get('STORE_SHOTS_OUT')
RAW = pathlib.Path(_raw_env) if _raw_env else ROOT / 'tool' / 'screenshots' / 'raw'
OUT = (
    pathlib.Path(_out_env)
    if _out_env
    else ROOT / 'docs' / 'app-store' / 'screenshots'
)
# Anh gop de xem nhanh: canh thu muc dich khi dung thu muc rieng.
SHEETS = OUT.parent if _out_env else ROOT / 'tool' / 'screenshots'

# Anh gop chi de xem nhanh. Cong cu xem anh cua AI bao loi
# IMAGE_DIMENSION_EXCEEDED neu mot canh > 3000 px, va cuoc tro chuyen hong
# luon. Giu moi canh cua anh gop <= 2000 px.
MAX_SHEET_SIDE = 2000

HEAD_FONT = str(ROOT / 'assets' / 'fonts' / 'Nunito-900.ttf')
STATUS_FONT = str(ROOT / 'assets' / 'fonts' / 'Nunito-800.ttf')

# Mau nen theo theme mac dinh Little Forest (lib/style/themes.dart): nen
# F4F9EF, mau trang tri CFE8B5, chu 1F2A1C.
BG_TOP = (244, 249, 239)
BG_BOTTOM = (207, 232, 181)
INK = (31, 42, 28)
SHADOW = (30, 60, 25)

# Hai co man hinh iPhone App Store Connect nhan: 6.9 inch va 6.3 inch.
IPHONE_SIZES = [(1290, 2796), (1206, 2622)]

# Co iPad 13 inch. BAT BUOC vi app ho tro iPad (TARGETED_DEVICE_FAMILY = 1,2).
IPAD = (2064, 2752)

# Thu tu anh tren store, va cau tieu de di kem.
# Thu tu file ra 1.png..7.png theo thu tu trong danh sach nay, KHONG theo so
# dau ten anh tho. '7-family' (moi con mot ho so, cho phu huynh) dung thu 2 vi
# anh 1 den 3 la nhung anh nguoi xem thay dau tien; giu ten cu cua cac anh
# khac de khoi vo cho khac.
SHOTS = [
    '1-home',
    '7-family',
    '2-day',
    '3-week',
    '4-tasks',
    '5-share',
    '6-themes',
]

# Cau tieu de viet nhu nguoi Viet noi, khong dich may tu tieng Anh. Ban tieng
# Anh cung viet lai cho tu nhien, khong dich tung chu tu tieng Viet.
HEADLINES = {
    'vi': [
        'Hôm nay học gì,\nmở ra là thấy',
        'Nhà có hai con?\nMỗi con một hồ sơ',
        'Biết ngay\ntiết đang học',
        'Cả tuần học\ngọn trong một trang',
        'Bài tập và kiểm tra\nchung một danh sách',
        'Gửi thời khóa biểu\ncho bạn cùng lớp',
        'Bốn giao diện,\nchọn cái mình thích',
    ],
    'en': [
        "Today's lessons,\nthe moment you open it",
        'Two kids?\nOne profile each',
        "See which lesson\nis on right now",
        'Your whole week\non one screen',
        'Homework and tests\nin one list',
        'Send your timetable\nto classmates',
        'Four looks.\nPick your favourite.',
    ],
}

# Anh lich tuan tren iPhone (nay la anh 4, chi so 3 vi anh ho so chen vao vi
# tri 2): bang tuan rong hon man hinh, cac cot cuoi (sau thu Nam) phai vuot
# ngang moi thay. Cau "ca tuan gon trong mot trang" chi dung tren iPad, nen
# iPhone dung cau khac. Chi so la vi tri anh trong SHOTS (0-based).
#
# Anh chon giao dien (anh 7): 4 the cao hon man hinh iPhone. Cong cu chup
# cuon danh sach (tool/screenshots_test.dart, showAllThemeNames) de ca 4 ten
# theme deu doc duoc, nen iPhone van dung cau "Bon giao dien" nhu iPad. Neu
# sau nay ten the dau bi cat, them cau khong noi so vao day (chi so 6).
IPHONE_HEADLINES = {
    'vi': {3: 'Cả tuần học,\nvuốt là thấy'},
    'en': {3: 'Your whole week,\njust swipe'},
}

# Kiem som: moi ngon ngu du mot cau cho moi anh.
for _lang, _heads in HEADLINES.items():
    assert len(_heads) == len(SHOTS), f'{_lang}: {len(_heads)} cau, {len(SHOTS)} anh'


def iphone_heads(lang: str) -> list[str]:
    """Cau tieu de cua iPhone: nhu HEADLINES, tru cac anh co cau rieng."""
    heads = list(HEADLINES[lang])
    for i, text in IPHONE_HEADLINES.get(lang, {}).items():
        heads[i] = text
    return heads


def gradient(w: int, h: int) -> Image.Image:
    img = Image.new('RGB', (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / (h - 1)
        d.line(
            [(0, y), (w, y)],
            fill=tuple(
                round(BG_TOP[i] + (BG_BOTTOM[i] - BG_TOP[i]) * t) for i in range(3)
            ),
        )
    return img


def fit_font(lines: list[str], max_w: int, start: int) -> ImageFont.FreeTypeFont:
    """Giam co chu cho tới khi dong dai nhat vua be ngang cho phep."""
    size = start
    while size > 40:
        f = ImageFont.truetype(HEAD_FONT, size)
        if all(f.getbbox(line)[2] - f.getbbox(line)[0] <= max_w for line in lines):
            return f
        size -= 2
    return ImageFont.truetype(HEAD_FONT, size)


def iphone_status_bar(shot: Image.Image) -> Image.Image:
    """Ve thanh trang thai 9:41 vao dai trong ma app de lai o dinh man hinh.

    Toa do tinh theo DIEM (pt) roi doi sang diem anh, de doc de hon so voi
    viet thang so diem anh. Man hinh goc rong 430pt o ty le 3x.
    """
    shot = shot.copy()
    d = ImageDraw.Draw(shot)
    u = shot.width / 430.0

    cy = 29 * u
    d.text(
        (54 * u, cy),
        '9:41',
        font=ImageFont.truetype(STATUS_FONT, round(17 * u)),
        fill=INK,
        anchor='mm',
    )

    # Cot song tin hieu.
    x, base = 338 * u, cy + 6 * u
    for i, hgt in enumerate((5, 7.5, 10, 12.5)):
        d.rounded_rectangle(
            [x + i * 5 * u, base - hgt * u, x + i * 5 * u + 3.4 * u, base],
            round(1 * u),
            fill=INK,
        )

    # Hinh re quat wifi.
    wx, wy = 371 * u, cy + 6 * u
    for r in (11, 7.5, 4):
        d.arc(
            [wx - r * u, wy - r * u, wx + r * u, wy + r * u],
            225,
            315,
            fill=INK,
            width=round(2.3 * u),
        )
    d.ellipse([wx - 1.7 * u, wy - 3 * u, wx + 1.7 * u, wy + 0.4 * u], fill=INK)

    # Vien pin.
    bx = 388 * u
    d.rounded_rectangle(
        [bx, cy - 5.5 * u, bx + 22 * u, cy + 5.5 * u],
        round(3 * u),
        outline=INK,
        width=round(1.3 * u),
    )
    d.rounded_rectangle(
        [bx + 2.4 * u, cy - 3.2 * u, bx + 19 * u, cy + 3.2 * u], round(1.7 * u), fill=INK
    )
    d.rounded_rectangle(
        [bx + 23 * u, cy - 2 * u, bx + 24.7 * u, cy + 2 * u], round(0.7 * u), fill=INK
    )
    return shot


def ipad_status_bar(shot: Image.Image) -> Image.Image:
    """Gio ben trai, wifi va pin ben phai, trong dai 24pt o dinh man hinh iPad.

    Man hinh goc rong 1032pt o ty le 2x.
    """
    shot = shot.copy()
    d = ImageDraw.Draw(shot)
    u = shot.width / 1032.0

    cy = 12 * u
    d.text(
        (24 * u, cy),
        '9:41',
        font=ImageFont.truetype(STATUS_FONT, round(14 * u)),
        fill=INK,
        anchor='lm',
    )

    bx = shot.width - 24 * u - 25 * u
    d.rounded_rectangle(
        [bx, cy - 5.5 * u, bx + 23 * u, cy + 5.5 * u],
        round(3 * u),
        outline=INK,
        width=round(1.5 * u),
    )
    d.rounded_rectangle(
        [bx + 2.5 * u, cy - 3 * u, bx + 20.5 * u, cy + 3 * u], round(1.5 * u), fill=INK
    )
    d.rounded_rectangle(
        [bx + 24.5 * u, cy - 2 * u, bx + 26.5 * u, cy + 2 * u], round(1 * u), fill=INK
    )

    wx, wy = bx - 17 * u, cy + 5 * u
    for r in (12, 8, 4):
        d.arc(
            [wx - r * u, wy - r * u, wx + r * u, wy + r * u],
            225,
            315,
            fill=INK,
            width=round(2.5 * u),
        )
    d.ellipse([wx - 2 * u, wy - 3.5 * u, wx + 2 * u, wy + 0.5 * u], fill=INK)
    return shot


def compose_iphone(screen: Image.Image, headline: str, W: int, H: int) -> Image.Image:
    k = W / 1290.0
    canvas = gradient(W, H)

    scr_w = round(840 * k)
    scr_h = round(screen.height * scr_w / screen.width)
    screen = screen.resize((scr_w, scr_h), Image.LANCZOS)
    bezel = round(26 * k)
    ph_w, ph_h = scr_w + 2 * bezel, scr_h + 2 * bezel
    ph_x = (W - ph_w) // 2
    ph_y = H - ph_h - round(120 * k)
    r_out, r_in = round(156 * k), round(130 * k)

    # Tieu de, can giua dai trong o phia tren khung may.
    lines = headline.split('\n')
    font = fit_font(lines, W - round(160 * k), round(104 * k))
    line_h = round(font.size * 1.22)
    y = (ph_y - line_h * len(lines)) // 2 + round(14 * k)
    d = ImageDraw.Draw(canvas)
    for line in lines:
        d.text((W // 2, y), line, font=font, fill=INK, anchor='mt')
        y += line_h

    # Bong do mem duoi khung may.
    shadow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        [ph_x + round(18 * k), ph_y + round(44 * k),
         ph_x + ph_w + round(18 * k), ph_y + ph_h + round(44 * k)],
        r_out,
        fill=105,
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(40 * k))
    canvas = Image.composite(Image.new('RGB', (W, H), SHADOW), canvas, shadow)
    d = ImageDraw.Draw(canvas)

    # Nut ben canh, vien kim loai, vien den.
    btn = (30, 30, 32)
    for top, bot in ((300, 380), (430, 560), (590, 720)):
        d.rounded_rectangle(
            [ph_x - round(9 * k), ph_y + top * k, ph_x + round(4 * k), ph_y + bot * k],
            round(5 * k),
            fill=btn,
        )
    d.rounded_rectangle(
        [ph_x + ph_w - round(4 * k), ph_y + 460 * k,
         ph_x + ph_w + round(9 * k), ph_y + 640 * k],
        round(5 * k),
        fill=btn,
    )
    d.rounded_rectangle(
        [ph_x - round(3 * k), ph_y - round(3 * k),
         ph_x + ph_w + round(3 * k), ph_y + ph_h + round(3 * k)],
        r_out + round(3 * k),
        fill=(88, 86, 84),
    )
    d.rounded_rectangle(
        [ph_x, ph_y, ph_x + ph_w, ph_y + ph_h], r_out, fill=(18, 18, 20)
    )

    # Man hinh, bo goc.
    mask = Image.new('L', screen.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, scr_w - 1, scr_h - 1], r_in, fill=255)
    canvas.paste(screen, (ph_x + bezel, ph_y + bezel), mask)
    d = ImageDraw.Draw(canvas)

    # Dynamic Island.
    di_w, di_h = round(250 * k), round(74 * k)
    di_y = ph_y + bezel + round(24 * k)
    d.rounded_rectangle(
        [W // 2 - di_w // 2, di_y, W // 2 + di_w // 2, di_y + di_h],
        di_h // 2,
        fill=(0, 0, 0),
    )

    # Vach home.
    hi_w = round(300 * k)
    hy = ph_y + bezel + scr_h - round(24 * k)
    d.rounded_rectangle(
        [W // 2 - hi_w // 2, hy - round(9 * k), W // 2 + hi_w // 2, hy],
        round(5 * k),
        fill=INK,
    )
    return canvas.convert('RGB')


def compose_ipad(screen: Image.Image, headline: str) -> Image.Image:
    W, H = IPAD
    canvas = gradient(W, H)

    scr_w = 1600
    scr_h = round(screen.height * scr_w / screen.width)
    screen = screen.resize((scr_w, scr_h), Image.LANCZOS)
    bezel = 40
    ph_w, ph_h = scr_w + 2 * bezel, scr_h + 2 * bezel
    ph_x = (W - ph_w) // 2
    ph_y = H - ph_h - 110
    r_out, r_in = 96, 60

    lines = headline.split('\n')
    font = fit_font(lines, W - 300, 150)
    line_h = round(font.size * 1.22)
    y = (ph_y - line_h * len(lines)) // 2 + 16
    d = ImageDraw.Draw(canvas)
    for line in lines:
        d.text((W // 2, y), line, font=font, fill=INK, anchor='mt')
        y += line_h

    shadow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        [ph_x + 24, ph_y + 50, ph_x + ph_w + 24, ph_y + ph_h + 50], r_out, fill=105
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(50))
    canvas = Image.composite(Image.new('RGB', (W, H), SHADOW), canvas, shadow)
    d = ImageDraw.Draw(canvas)

    btn = (30, 30, 32)
    d.rounded_rectangle(
        [ph_x + ph_w - 260, ph_y - 10, ph_x + ph_w - 140, ph_y + 4], 5, fill=btn
    )
    for top, bot in ((180, 300), (330, 450)):
        d.rounded_rectangle(
            [ph_x + ph_w - 4, ph_y + top, ph_x + ph_w + 10, ph_y + bot], 5, fill=btn
        )
    d.rounded_rectangle(
        [ph_x - 4, ph_y - 4, ph_x + ph_w + 4, ph_y + ph_h + 4],
        r_out + 4,
        fill=(88, 86, 84),
    )
    d.rounded_rectangle([ph_x, ph_y, ph_x + ph_w, ph_y + ph_h], r_out, fill=(18, 18, 20))

    mask = Image.new('L', screen.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, scr_w - 1, scr_h - 1], r_in, fill=255)
    canvas.paste(screen, (ph_x + bezel, ph_y + bezel), mask)
    d = ImageDraw.Draw(canvas)

    # Camera truoc o vien tren, va vach home.
    d.ellipse(
        [W // 2 - 8, ph_y + bezel // 2 - 8, W // 2 + 8, ph_y + bezel // 2 + 8],
        fill=(45, 45, 52),
    )
    hy = ph_y + bezel + scr_h - 16
    d.rounded_rectangle([W // 2 - 180, hy - 9, W // 2 + 180, hy], 5, fill=INK)
    return canvas.convert('RGB')


def _need(path: pathlib.Path, how: str) -> Image.Image:
    if not path.exists():
        raise SystemExit(f'Thieu {path}\nChay truoc: {how}')
    return Image.open(path).convert('RGB')


def clear_folder(folder: pathlib.Path) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    for old in glob.glob(str(folder / '*.png')):
        os.remove(old)


def main() -> None:
    made = 0

    # iPhone: ảnh 3 dùng câu riêng (bảng tuần phải vuốt ngang mới thấy hết).
    for lang in HEADLINES:
        heads = iphone_heads(lang)
        screens = [
            iphone_status_bar(
                _need(
                    RAW / f'iphone-{lang}-{name}.png',
                    'flutter test tool/screenshots_test.dart --update-goldens',
                )
            )
            for name in SHOTS
        ]
        for W, H in IPHONE_SIZES:
            folder = OUT / f'{W}x{H}' / lang
            clear_folder(folder)
            for n, (screen, head) in enumerate(zip(screens, heads), start=1):
                img = compose_iphone(screen, head, W, H)
                assert img.size == (W, H) and img.mode == 'RGB'
                img.save(folder / f'{n}.png', optimize=True)
                made += 1

    # iPad.
    for lang, heads in HEADLINES.items():
        folder = OUT / f'{IPAD[0]}x{IPAD[1]}' / lang
        clear_folder(folder)
        for n, (name, head) in enumerate(zip(SHOTS, heads), start=1):
            screen = ipad_status_bar(
                _need(
                    RAW / f'ipad-{lang}-{name}.png',
                    'flutter test tool/screenshots_test.dart --update-goldens '
                    '--dart-define=DEVICE=ipad',
                )
            )
            img = compose_ipad(screen, head)
            assert img.size == IPAD and img.mode == 'RGB'
            img.save(folder / f'{n}.png', optimize=True)
            made += 1

    print(f'Da tao {made} anh trong {OUT}')

    # Anh gop de xem nhanh, moi co mot tam: hang tren vi, hang duoi en.
    # Khong gui len store.
    sheets = SHEETS
    for old in glob.glob(str(sheets / 'sheet_*.png')):
        os.remove(old)
    n, gap, th = len(SHOTS), 20, 900
    for W, H in IPHONE_SIZES + [IPAD]:
        tw = round(W * th / H)
        sheet = Image.new(
            'RGB', (n * tw + (n + 1) * gap, 2 * th + 3 * gap), (255, 255, 255)
        )
        for row, lang in enumerate(HEADLINES):
            for i in range(n):
                im = Image.open(OUT / f'{W}x{H}' / lang / f'{i + 1}.png')
                sheet.paste(
                    im.resize((tw, th), Image.LANCZOS),
                    (gap + i * (tw + gap), gap + row * (th + gap)),
                )
        if max(sheet.size) > MAX_SHEET_SIDE:
            k = MAX_SHEET_SIDE / max(sheet.size)
            sheet = sheet.resize(
                (round(sheet.width * k), round(sheet.height * k)), Image.LANCZOS
            )
        sheet.save(sheets / f'sheet_{W}x{H}.png')

    print(f'Anh gop de xem nhanh: {sheets}\\sheet_<co>.png')


if __name__ == '__main__':
    main()
