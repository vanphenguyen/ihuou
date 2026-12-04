"""Tạo ảnh màn hình chờ (launch screen) iHuou từ app icon mới.

Chạy ở thư mục gốc repo: python tool/make_launch_image.py

Đọc assets/icon/icon.png (icon mới, 1024x1024) và ghi 3 file vào
ios/Runner/Assets.xcassets/LaunchImage.imageset/.

Kích thước ảnh giữ NGUYÊN 168x185 pt vì LaunchScreen.storyboard khai báo đúng
kích thước này. Nền ảnh trong suốt; màu nền màn hình chờ nằm trong storyboard.
Làm lại icon (tool/make_app_icon.py) thì chạy lại file này cho hai nơi khớp nhau.
"""
from PIL import Image, ImageDraw

SOURCE = 'assets/icon/icon.png'
OUT = 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
CANVAS = (168, 185)  # điểm (pt), khớp storyboard
TILE = 112           # cạnh ô icon, pt
RADIUS = 0.2237      # độ bo góc của icon iOS
SS = 4               # vẽ mặt nạ to gấp 4 rồi thu nhỏ để mép mịn


def tile(px):
    src = Image.open(SOURCE).convert('RGB').resize((px, px), Image.LANCZOS)
    big = px * SS
    mask = Image.new('L', (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, big - 1, big - 1], radius=round(big * RADIUS), fill=255
    )
    out = src.convert('RGBA')
    out.putalpha(mask.resize((px, px), Image.LANCZOS))
    return out


def main():
    files = ((1, 'LaunchImage.png'), (2, 'LaunchImage@2x.png'), (3, 'LaunchImage@3x.png'))
    for scale, name in files:
        w, h = CANVAS[0] * scale, CANVAS[1] * scale
        px = TILE * scale
        canvas = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        canvas.alpha_composite(tile(px), ((w - px) // 2, (h - px) // 2))
        canvas.save(f'{OUT}/{name}')
        print(name, canvas.size, canvas.mode)


if __name__ == '__main__':
    main()
