"""Tạo app icon iHuou từ ảnh khuôn mặt hươu (tư thế 5).

Chạy ở thư mục gốc repo: python tool/make_app_icon.py
Sau đó: dart run flutter_launcher_icons

Ra 2 file:
- assets/icon/icon.png: 1024x1024, RGB, KHÔNG trong suốt (Apple bắt buộc).
- assets/icon/icon_foreground.png: 1024x1024 nền trong suốt, mặt hươu nằm
  trong vùng an toàn giữa ảnh (cho icon thích ứng của Android).

Khi có ảnh khuôn mặt 1024 riêng, đổi SOURCE rồi chạy lại.
"""
from PIL import Image, ImageDraw, ImageFilter

SOURCE = 'assets/mascot/explorer/5.png'
SIZE = 1024
# Màu Little Forest: nền xanh lá nhạt, viền tối hơn một chút ở mép.
INNER = (214, 238, 192)
OUTER = (150, 201, 120)


def face(target_width):
    src = Image.open(SOURCE).convert('RGBA')
    src = src.crop(src.getchannel('A').getbbox())
    h = round(src.height * target_width / src.width)
    big = src.resize((target_width, h), Image.LANCZOS)
    # Ảnh gốc nhỏ (~420px) nên phóng lên hơi mềm: làm nét nhẹ lại.
    rgb = big.convert('RGB').filter(ImageFilter.UnsharpMask(radius=2, percent=60, threshold=2))
    rgb.putalpha(big.getchannel('A'))
    return rgb


def background():
    bg = Image.new('RGB', (SIZE, SIZE), OUTER)
    steps = 160
    d = ImageDraw.Draw(bg)
    for i in range(steps):
        t = i / (steps - 1)
        r = round(SIZE * 0.78 * (1 - t) + SIZE * 0.05)
        col = tuple(round(OUTER[k] * (1 - t) + INNER[k] * t) for k in range(3))
        c = SIZE // 2
        d.ellipse([c - r, c - r - 40, c + r, c + r - 40], fill=col)
    return bg.filter(ImageFilter.GaussianBlur(18))


def paste_center(canvas, img, dy=0):
    x = (SIZE - img.width) // 2
    y = (SIZE - img.height) // 2 + dy
    shadow = Image.new('RGBA', img.size, (40, 70, 30, 0))
    shadow.putalpha(img.getchannel('A').point(lambda a: a * 0.35))
    shadow = shadow.filter(ImageFilter.GaussianBlur(14))
    canvas.alpha_composite(shadow, (x, y + 18))
    canvas.alpha_composite(img, (x, y))


def main():
    # Icon chính: mặt hươu chiếm khoảng 78% bề ngang, nền đặc.
    canvas = background().convert('RGBA')
    # Đẩy xuống để phần áo chạm mép dưới icon, không lơ lửng giữa nền.
    paste_center(canvas, face(820), dy=150)
    icon = canvas.convert('RGB')
    icon.save('assets/icon/icon.png')

    # Lớp trước cho Android: mặt nhỏ hơn để nằm trong vùng an toàn 66%.
    fg = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    paste_center(fg, face(600), dy=20)
    fg.save('assets/icon/icon_foreground.png')

    print('icon.png', icon.size, icon.mode)
    print('icon_foreground.png', fg.size, fg.mode)


if __name__ == '__main__':
    main()
