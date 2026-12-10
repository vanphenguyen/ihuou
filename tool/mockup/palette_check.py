"""Tính độ tương phản (WCAG) cho bảng màu 2 theme, bản sáng và bản tối.

Chạy: python tool/mockup/palette_check.py
Chuẩn: chữ thường cần >= 4.5:1, chữ lớn (>=18pt hoặc đậm) và icon cần >= 3:1.
"""

THEMES = {
    'Little Forest · sáng': {
        'bg': '#F4F9EF', 'surface': '#FFFFFF', 'text': '#1F2A1C',
        'text2': '#4D5B48', 'primary': '#2E7D32', 'onPrimary': '#FFFFFF',
        'accent': '#FFF4D6', 'onAccent': '#7A4E00', 'line': '#DCE8D3',
    },
    'Little Forest · tối': {
        'bg': '#101A12', 'surface': '#1A271C', 'text': '#EEF5EA',
        'text2': '#B4C4AE', 'primary': '#7FD48A', 'onPrimary': '#0C2410',
        'accent': '#3A3214', 'onAccent': '#FFD27A', 'line': '#2A3A2C',
    },
    'Sweet Bloom · sáng': {
        'bg': '#FFF6F8', 'surface': '#FFFFFF', 'text': '#3A2230',
        'text2': '#6E5160', 'primary': '#C2185B', 'onPrimary': '#FFFFFF',
        'accent': '#FCE4EC', 'onAccent': '#8E1446', 'line': '#F0DCE4',
    },
    'Sweet Bloom · tối': {
        'bg': '#1E1418', 'surface': '#2A1C22', 'text': '#FCEFF3',
        'text2': '#D2B7C1', 'primary': '#F48FB1', 'onPrimary': '#3A0E1F',
        'accent': '#4A2A36', 'onAccent': '#FFD1E0', 'line': '#3D2A32',
    },
    'Brave Explorer · sáng': {
        'bg': '#F3F6FC', 'surface': '#FFFFFF', 'text': '#14203A',
        'text2': '#4A5874', 'primary': '#1D4ED8', 'onPrimary': '#FFFFFF',
        'accent': '#FFF1D6', 'onAccent': '#8A4B00', 'line': '#DCE3F0',
    },
    'Brave Explorer · tối': {
        'bg': '#0E1526', 'surface': '#18223A', 'text': '#EEF2FA',
        'text2': '#AEB9D0', 'primary': '#7FA6FF', 'onPrimary': '#0B1A3D',
        'accent': '#3A2E12', 'onAccent': '#FFC861', 'line': '#26324F',
    },
    # Pixel Pop (lib/style/themes.dart, ThemeShape.pixel). `primary` là màu
    # mực vì hay dùng làm màu chữ; vàng chỉ là khối nền có viền.
    'Pixel Pop · sáng': {
        'bg': '#FFF6E5', 'surface': '#FFFFFF', 'text': '#111111',
        'text2': '#544A3C', 'primary': '#111111', 'onPrimary': '#FFD23F',
        'accent': '#FFD23F', 'onAccent': '#111111', 'line': '#111111',
    },
    'Pixel Pop · tối': {
        'bg': '#16141E', 'surface': '#262332', 'text': '#FAF4E8',
        'text2': '#C8C0D2', 'primary': '#FAF4E8', 'onPrimary': '#16141E',
        'accent': '#FFD23F', 'onAccent': '#111111', 'line': '#FAF4E8',
    },
}

# Khối nhấn của Pixel Pop: chữ trên khối luôn #111111, ở cả hai chế độ.
PIXEL_BLOCKS = {
    'vàng': '#FFD23F', 'hồng': '#FF7AA7', 'xanh lá mạ': '#B0EE5C',
    'xanh dương': '#80AAFF', 'đỏ': '#FF7068', 'tím': '#BE9CFF',
    'cam': '#FFA852',
}
# Chấm lưới nền: chỉ trang trí, phải RẤT nhạt so với nền (dưới 1,3:1).
PIXEL_GRID = {'sáng': ('#ECDEC4', '#FFF6E5'), 'tối': ('#2C283A', '#16141E')}


def check_pixel_blocks():
    fails = 0
    print('== Pixel Pop · chữ #111111 trên khối nhấn (cần 4.5)')
    for name, col in PIXEL_BLOCKS.items():
        r = ratio('#111111', col)
        ok = r >= 4.5
        fails += 0 if ok else 1
        print(f'  {"ĐẠT" if ok else "TRƯỢT":5} {r:5.2f}:1 khối {name} {col}')
    print('== Pixel Pop · chấm lưới so với nền (cần dưới 1.3, chỉ trang trí)')
    for mode, (dot, bg) in PIXEL_GRID.items():
        r = ratio(dot, bg)
        ok = r < 1.3
        fails += 0 if ok else 1
        print(f'  {"ĐẠT" if ok else "TRƯỢT":5} {r:5.2f}:1 {mode}: {dot} trên {bg}')
    print('== Pixel Pop · viền và bóng (màu chữ chính) so với nền (cần 3.0)')
    for name in ('Pixel Pop · sáng', 'Pixel Pop · tối'):
        t = THEMES[name]
        for bg in ('bg', 'surface'):
            r = ratio(t['line'], t[bg])
            ok = r >= 3.0
            fails += 0 if ok else 1
            print(f'  {"ĐẠT" if ok else "TRƯỢT":5} {r:5.2f}:1 {name} viền trên {bg}')
    return fails

# (chữ, nền, mức tối thiểu, mô tả)
PAIRS = [
    ('text', 'bg', 4.5, 'Chữ chính trên nền'),
    ('text', 'surface', 4.5, 'Chữ chính trên thẻ'),
    ('text2', 'surface', 4.5, 'Chữ phụ trên thẻ'),
    ('text2', 'bg', 4.5, 'Chữ phụ trên nền'),
    ('onPrimary', 'primary', 4.5, 'Chữ trên nút chính'),
    ('primary', 'surface', 3.0, 'Màu chính (tab đang chọn, icon) trên thẻ'),
    ('onAccent', 'accent', 4.5, 'Chữ trên ô nhấn (tiết đang học)'),
]


def lum(hex_color):
    h = hex_color.lstrip('#')
    out = []
    for i in (0, 2, 4):
        c = int(h[i:i + 2], 16) / 255
        out.append(c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4)
    r, g, b = out
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def ratio(a, b):
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def _rgb(h):
    h = h.lstrip('#')
    return [int(h[i:i + 2], 16) for i in (0, 2, 4)]


def readable_on(fg, bg, need=4.5):
    """Giống `readableOn` trong lib/style/tokens.dart: đẩy fg về đen (nền sáng)
    hoặc trắng (nền tối) từng 1/20 cho tới khi đủ tỉ lệ."""
    if ratio(fg, bg) >= need:
        return fg
    towards = '#000000' if lum(bg) > 0.35 else '#FFFFFF'
    a, b = _rgb(fg), _rgb(towards)
    for i in range(1, 21):
        c = '#' + ''.join(
            f'{round(x + (y - x) * i / 20):02X}' for x, y in zip(a, b))
        if ratio(c, bg) >= need:
            return c
    return towards


# Chế độ "Tăng độ tương phản" của iOS: viền phải >= 3:1 so với thẻ và nền.
HC_LINE_NEED = 3.0
HC_LINE_TARGET = 3.2  # GlassTokens.highContrastLine trong tokens.dart


def check_high_contrast_lines():
    fails = 0
    print('== Viền khi bật Tăng độ tương phản (cần >= 3.0 so với thẻ và nền)')
    for name, t in THEMES.items():
        normal = ratio(t['line'], t['surface'])
        line = readable_on(
            readable_on(t['line'], t['bg'], HC_LINE_TARGET),
            t['surface'], HC_LINE_TARGET)
        on_card, on_bg = ratio(line, t['surface']), ratio(line, t['bg'])
        ok = on_card >= HC_LINE_NEED and on_bg >= HC_LINE_NEED
        fails += 0 if ok else 1
        mark = 'ĐẠT' if ok else 'TRƯỢT'
        print(f'  {mark:5} {name}: thường {normal:.2f}:1 -> cao {on_card:.2f}:1'
              f' (thẻ), {on_bg:.2f}:1 (nền), màu {line}')
    return fails


SUBJECTS = {
    'sáng': ['#2F6FED', '#C2410C', '#7C3AED', '#15803D', '#0F766E', '#A16207'],
    'tối': ['#7FA6FF', '#FFB27A', '#C4A8FF', '#6EDC9A', '#5EEAD4', '#FCD34D'],
}
SUBJECT_NAMES = ['Toán', 'Văn', 'Anh', 'Lý', 'Hóa', 'Sinh']


def blend(fg, bg, a):
    """Màu fg phủ độ mờ a lên nền bg (ô nền của icon môn học)."""
    f, b = fg.lstrip('#'), bg.lstrip('#')
    out = ''
    for i in (0, 2, 4):
        v = round(int(f[i:i + 2], 16) * a + int(b[i:i + 2], 16) * (1 - a))
        out += f'{v:02X}'
    return '#' + out


def check_subjects():
    fails = 0
    for name, t in THEMES.items():
        mode = 'tối' if 'tối' in name else 'sáng'
        print(f'== Icon môn · {name}')
        for sname, col in zip(SUBJECT_NAMES, SUBJECTS[mode]):
            tile = blend(col, t['surface'], 0.16)
            r = ratio(col, tile)
            ok = r >= 3.0
            fails += 0 if ok else 1
            mark = 'ĐẠT' if ok else 'TRƯỢT'
            print(f'  {mark:5} {r:5.2f}:1 (cần 3.0) {sname}: {col} trên ô {tile}')
    return fails


# Màu "quá hạn" dùng chung cho mọi theme (cam đỏ), bản sáng và bản tối.
WARN = {'sáng': '#C2410C', 'tối': '#FF9466'}


if __name__ == '__main__':
    fails = check_subjects()
    fails += check_high_contrast_lines()
    fails += check_pixel_blocks()
    lowest = {}
    for name, t in THEMES.items():
        mode = 'tối' if 'tối' in name else 'sáng'
        t = dict(t, warn=WARN[mode])
        pairs = PAIRS + [
            ('warn', 'surface', 4.5, 'Chữ quá hạn trên thẻ'),
            ('warn', 'bg', 4.5, 'Chữ quá hạn trên nền'),
        ]
        print(f'== {name}')
        for fg, bg, need, label in pairs:
            r = ratio(t[fg], t[bg])
            ok = r >= need
            fails += 0 if ok else 1
            mark = 'ĐẠT' if ok else 'TRƯỢT'
            lowest[name] = min(lowest.get(name, 99), r / need)
            print(f'  {mark:5} {r:5.2f}:1 (cần {need}) {label}: {t[fg]} trên {t[bg]}')
    print('Tỉ lệ thấp nhất so với mức cần (1.00 = vừa đủ):')
    for name, v in lowest.items():
        print(f'  {name}: {v:.2f}')
    print('Tổng số cặp trượt:', fails)
