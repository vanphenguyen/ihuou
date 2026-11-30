"""Tính độ tương phản (WCAG) cho bảng màu 2 theme, bản sáng và bản tối.

Chạy: python tool/mockup/palette_check.py
Chuẩn: chữ thường cần >= 4.5:1, chữ lớn (>=18pt hoặc đậm) và icon cần >= 3:1.
"""

THEMES = {
    'Little Forest · sáng': {
        'bg': '#F4F9EF', 'surface': '#FFFFFF', 'text': '#1F2A1C',
        'text2': '#4D5B48', 'primary': '#2E7D32', 'onPrimary': '#FFFFFF',
        'accent': '#FFF4D6', 'onAccent': '#7A4E00',
    },
    'Little Forest · tối': {
        'bg': '#101A12', 'surface': '#1A271C', 'text': '#EEF5EA',
        'text2': '#B4C4AE', 'primary': '#7FD48A', 'onPrimary': '#0C2410',
        'accent': '#3A3214', 'onAccent': '#FFD27A',
    },
    'Sweet Bloom · sáng': {
        'bg': '#FFF6F8', 'surface': '#FFFFFF', 'text': '#3A2230',
        'text2': '#6E5160', 'primary': '#C2185B', 'onPrimary': '#FFFFFF',
        'accent': '#FCE4EC', 'onAccent': '#8E1446',
    },
    'Sweet Bloom · tối': {
        'bg': '#1E1418', 'surface': '#2A1C22', 'text': '#FCEFF3',
        'text2': '#D2B7C1', 'primary': '#F48FB1', 'onPrimary': '#3A0E1F',
        'accent': '#4A2A36', 'onAccent': '#FFD1E0',
    },
    'Brave Explorer · sáng': {
        'bg': '#F3F6FC', 'surface': '#FFFFFF', 'text': '#14203A',
        'text2': '#4A5874', 'primary': '#1D4ED8', 'onPrimary': '#FFFFFF',
        'accent': '#FFF1D6', 'onAccent': '#8A4B00',
    },
    'Brave Explorer · tối': {
        'bg': '#0E1526', 'surface': '#18223A', 'text': '#EEF2FA',
        'text2': '#AEB9D0', 'primary': '#7FA6FF', 'onPrimary': '#0B1A3D',
        'accent': '#3A2E12', 'onAccent': '#FFC861',
    },
}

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
