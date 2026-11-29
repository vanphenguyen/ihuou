"""Vẽ biểu tượng app iHuou: đầu hươu cách điệu trên nền xanh ngọc.

BRD mục 2.3 chốt linh vật là con hươu ("iHuou" đọc gần với "hươu"), phong cách
thân thiện, hiện đại, không quá trẻ con.

Vẽ bằng code để sửa lại lúc nào cũng được, và để không phải mang file thiết kế
vào repo. Vẽ ở cỡ lớn gấp 3 rồi thu nhỏ, nên viền cong mịn.

Chạy từ thư mục gốc project:  python tool/make_icon.py

Kết quả:
  assets/icon/icon.png            1024x1024, nền đặc (Apple không cho nền trong)
  assets/icon/icon_foreground.png 1024x1024, chỉ có hươu, nền trong (cho Android)

Sau khi chạy, tạo lại biểu tượng cho từng nền tảng:
  dart run flutter_launcher_icons
"""

from __future__ import annotations

import pathlib

from PIL import Image, ImageChops, ImageDraw

SIZE = 1024
SCALE = 3           # vẽ lớn gấp 3 rồi thu nhỏ cho mịn
N = SIZE * SCALE

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / 'assets' / 'icon'

# Màu thương hiệu, cùng tông với theme mặc định (xanh ngọc).
TEAL_TOP = (28, 132, 112)
TEAL_BOTTOM = (14, 78, 68)
WHITE = (255, 255, 255)


def gradient(n: int) -> Image.Image:
    """Nền chuyển màu dọc."""
    img = Image.new('RGB', (n, n))
    d = ImageDraw.Draw(img)
    for y in range(n):
        t = y / (n - 1)
        d.line(
            [(0, y), (n, y)],
            fill=tuple(
                round(TEAL_TOP[i] + (TEAL_BOTTOM[i] - TEAL_TOP[i]) * t)
                for i in range(3)
            ),
        )
    return img


def rotated_ellipse(
    n: int, cx: float, cy: float, w: float, h: float, angle: float
) -> Image.Image:
    """Một hình bầu dục đã quay, dùng cho tai hươu."""
    layer = Image.new('L', (n, n), 0)
    ImageDraw.Draw(layer).ellipse(
        [(cx - w / 2) * n, (cy - h / 2) * n, (cx + w / 2) * n, (cy + h / 2) * n],
        fill=255,
    )
    return layer.rotate(angle, center=(cx * n, cy * n), resample=Image.BICUBIC)


def deer_mask(n: int) -> Image.Image:
    """Mặt nạ hình đầu hươu: trắng là phần có hình."""
    mask = Image.new('L', (n, n), 0)
    d = ImageDraw.Draw(mask)

    line_w = round(0.028 * n)
    cap = 0.028

    def ell(cx: float, cy: float, w: float, h: float) -> None:
        d.ellipse(
            [(cx - w / 2) * n, (cy - h / 2) * n, (cx + w / 2) * n, (cy + h / 2) * n],
            fill=255,
        )

    def pt(x: float, y: float) -> tuple[float, float]:
        return (x * n, y * n)

    # Gạc hươu: nhánh chính và hai nhánh con, vẽ đối xứng hai bên.
    for side in (1, -1):

        def mx(x: float) -> float:
            return 0.5 + side * (x - 0.5)

        beam = [pt(mx(0.447), 0.352), pt(mx(0.408), 0.272), pt(mx(0.352), 0.190)]
        d.line(beam, fill=255, width=line_w, joint='curve')
        tine1 = [pt(mx(0.421), 0.296), pt(mx(0.323), 0.268)]
        tine2 = [pt(mx(0.381), 0.232), pt(mx(0.309), 0.148)]
        d.line(tine1, fill=255, width=line_w)
        d.line(tine2, fill=255, width=line_w)
        # Bo tròn hai đầu mỗi nhánh.
        for x, y in [
            (mx(0.447), 0.352),
            (mx(0.352), 0.190),
            (mx(0.421), 0.296),
            (mx(0.323), 0.268),
            (mx(0.381), 0.232),
            (mx(0.309), 0.148),
        ]:
            ell(x, y, cap, cap)

    # Tai: bầu dục nghiêng ra ngoài.
    for side, angle in ((1, 26), (-1, -26)):
        cx = 0.5 + side * (0.335 - 0.5) * -1 if side == -1 else 0.335
        cx = 0.335 if side == 1 else 0.665
        mask = ImageChops.lighter(
            mask, rotated_ellipse(n, cx, 0.452, 0.104, 0.188, angle)
        )

    # Vẽ tiếp phần mặt lên mặt nạ đã ghép tai.
    d = ImageDraw.Draw(mask)

    def ell2(cx: float, cy: float, w: float, h: float) -> None:
        d.ellipse(
            [(cx - w / 2) * n, (cy - h / 2) * n, (cx + w / 2) * n, (cy + h / 2) * n],
            fill=255,
        )

    # Mặt: phần trên rộng, phần mõm hẹp hơn, ghép hai bầu dục.
    ell2(0.5, 0.515, 0.300, 0.270)
    ell2(0.5, 0.642, 0.198, 0.196)
    return mask


def face_details(n: int) -> Image.Image:
    """Mắt và mũi, vẽ bằng màu nền để trông như khoét lỗ."""
    layer = Image.new('L', (n, n), 0)
    d = ImageDraw.Draw(layer)

    def ell(cx: float, cy: float, w: float, h: float) -> None:
        d.ellipse(
            [(cx - w / 2) * n, (cy - h / 2) * n, (cx + w / 2) * n, (cy + h / 2) * n],
            fill=255,
        )

    ell(0.432, 0.527, 0.044, 0.052)   # mắt trái
    ell(0.568, 0.527, 0.044, 0.052)   # mắt phải
    ell(0.5, 0.672, 0.062, 0.046)     # mũi
    return layer


def deer_rgba(n: int) -> Image.Image:
    """Hình hươu trên nền trong suốt, đã cắt sát viền.

    Cắt theo viền thật rồi mới căn giữa, vì toạ độ vẽ tay không bao giờ cân
    sẵn: bản vẽ đầu tiên bị lệch lên trên và chừa trống cả một phần tư phía
    dưới.
    """
    deer = deer_mask(n)
    details = face_details(n)

    layer = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    layer.paste(Image.new('RGBA', (n, n), WHITE + (255,)), mask=deer)
    layer.paste(Image.new('RGBA', (n, n), TEAL_BOTTOM + (255,)), mask=details)

    box = deer.getbbox()
    return layer.crop(box) if box else layer


def place(art: Image.Image, canvas_size: int, fill: float) -> Image.Image:
    """Thu hình hươu về tỉ lệ [fill] của khung rồi căn giữa."""
    target = round(canvas_size * fill)
    w, h = art.size
    scale = target / max(w, h)
    small = art.resize((max(1, round(w * scale)), max(1, round(h * scale))), Image.LANCZOS)
    out = Image.new('RGBA', (canvas_size, canvas_size), (0, 0, 0, 0))
    out.paste(
        small,
        ((canvas_size - small.width) // 2, (canvas_size - small.height) // 2),
        small,
    )
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    art = deer_rgba(N)

    # Biểu tượng chính: nền đặc, không kênh trong suốt (Apple không nhận nền
    # trong). Hình chiếm 76% khung, chừa lề cho góc bo của iOS.
    icon = gradient(SIZE)
    art_icon = place(art, SIZE, 0.76)
    icon.paste(art_icon, (0, 0), art_icon)
    icon.save(OUT / 'icon.png')

    # Bản nền trong cho biểu tượng Android dạng lớp: hệ thống cắt mất viền
    # ngoài nên hình chỉ chiếm 56%.
    place(art, SIZE, 0.56).save(OUT / 'icon_foreground.png')

    print(f'Da ghi {OUT / "icon.png"} va {OUT / "icon_foreground.png"}')


if __name__ == '__main__':
    main()
