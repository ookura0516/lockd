"""LOCKD: THE ROOM のアプリアイコン生成。
near-black 背景に、合成を象徴する2枚のカードと、金色の南京錠＋鍵穴。
"""
from PIL import Image, ImageDraw
import math

S = 1024
BG_TOP = (33, 30, 43)      # 0xF211E2B-ish indigo
BG_BOT = (12, 10, 18)      # near black
GOLD = (201, 162, 75)      # 0xC9A24B
GOLD_HI = (232, 197, 107)  # 0xE8C56B
CARD_A = (58, 52, 74)
CARD_B = (44, 40, 56)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def rounded(draw, box, r, fill, outline=None, width=0):
    draw.rounded_rectangle(box, radius=r, fill=fill, outline=outline, width=width)


def make(foreground_only=False):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    if not foreground_only:
        # 縦グラデ背景
        for y in range(S):
            d.line([(0, y), (S, y)], fill=lerp(BG_TOP, BG_BOT, y / S))

    cx, cy = S // 2, S // 2

    # 背後の2枚のカード（合成 A + B）
    def card(cxx, angle, fill):
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ld = ImageDraw.Draw(layer)
        w, h = 300, 410
        x0, y0 = cxx - w // 2, cy - h // 2 - 20
        rounded(ld, [x0, y0, x0 + w, y0 + h], 36, fill,
                outline=(255, 255, 255, 40), width=4)
        layer = layer.rotate(angle, center=(cxx, cy), resample=Image.BICUBIC)
        img.alpha_composite(layer)

    card(cx - 150, 12, (*CARD_B, 255))
    card(cx + 150, -12, (*CARD_A, 255))

    # 中央の "+"（合成の記号）を上部にうっすら
    d2 = ImageDraw.Draw(img)
    pls = 8
    # （錠で隠れるので控えめ。省略可）

    # 南京錠
    body_w, body_h = 380, 300
    bx0 = cx - body_w // 2
    by0 = cy - body_h // 2 + 70
    # シャックル（弧）
    sh_out = 150
    sh_in = 92
    sh_cx = cx
    sh_cy = by0 - 10
    d2.arc([sh_cx - sh_out, sh_cy - sh_out, sh_cx + sh_out, sh_cy + sh_out],
           start=180, end=360, fill=GOLD_HI, width=46)
    # シャックルの脚
    d2.rectangle([sh_cx - sh_out + 0, sh_cy, sh_cx - sh_out + 46, by0 + 30], fill=GOLD_HI)
    d2.rectangle([sh_cx + sh_out - 46, sh_cy, sh_cx + sh_out, by0 + 30], fill=GOLD_HI)

    # 錠前本体（金グラデ風：2色の角丸を重ねる）
    rounded(d2, [bx0, by0, bx0 + body_w, by0 + body_h], 56, GOLD)
    rounded(d2, [bx0 + 14, by0 + 14, bx0 + body_w - 14, by0 + body_h // 2],
            44, GOLD_HI)

    # 鍵穴
    kh_cx = cx
    kh_cy = by0 + body_h // 2 + 6
    r = 46
    d2.ellipse([kh_cx - r, kh_cy - r, kh_cx + r, kh_cy + r], fill=BG_BOT)
    d2.polygon([(kh_cx - 26, kh_cy + r + 70), (kh_cx + 26, kh_cy + r + 70),
                (kh_cx + 16, kh_cy + 10), (kh_cx - 16, kh_cy + 10)], fill=BG_BOT)

    return img


def main():
    full = make(False)
    full.save("assets/icon/icon.png")
    fg = make(True)
    # adaptive icon 前景は中央安全域に収まるよう少し縮小
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    scaled = fg.resize((int(S * 0.78), int(S * 0.78)), Image.LANCZOS)
    off = (S - scaled.width) // 2
    canvas.alpha_composite(scaled, (off, off))
    canvas.save("assets/icon/icon_foreground.png")
    print("icons written")


if __name__ == "__main__":
    main()
