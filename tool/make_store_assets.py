"""Play ストア用素材を生成。
- icon_512.png : ストア用アイコン（512x512、アルファ無し）
- feature_graphic.png : フィーチャーグラフィック（1024x500）
"""
from PIL import Image, ImageDraw, ImageFont
import os

OUT = "store"
os.makedirs(OUT, exist_ok=True)

BG_TOP = (42, 36, 56)
BG_BOT = (12, 10, 18)
GOLD = (201, 162, 75)
GOLD_HI = (232, 197, 107)
DIM = (154, 147, 168)
WHITE = (237, 233, 242)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def load_font(size, bold=True):
    candidates = [
        "/System/Library/Fonts/Hiragino Sans GB.ttc",
        "/System/Library/Fonts/ヒラギノ角ゴシック W6.ttc",
        "/System/Library/Fonts/ヒラギノ角ゴシック W7.ttc",
        "/Library/Fonts/Arial Unicode.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
    ]
    for c in candidates:
        if os.path.exists(c):
            try:
                return ImageFont.truetype(c, size)
            except Exception:
                continue
    return ImageFont.load_default()


def make_icon_512():
    src = Image.open("assets/icon/icon.png").convert("RGB")
    src = src.resize((512, 512), Image.LANCZOS)
    src.save(f"{OUT}/icon_512.png")


def make_feature():
    W, H = 1024, 500
    img = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(img)
    # 斜めグラデ背景
    for y in range(H):
        d.line([(0, y), (W, y)], fill=lerp(BG_TOP, BG_BOT, y / H))

    # 右側に大きなロック絵文字風 — 既存アイコンを流用
    lock = Image.open("assets/icon/icon_foreground.png").convert("RGBA")
    lock = lock.resize((430, 430), Image.LANCZOS)
    img.paste(lock, (W - 430 - 30, (H - 430) // 2), lock)

    # 左側にタイトル
    title_font = load_font(96)
    sub_font = load_font(34)
    tag_font = load_font(30)

    d.text((60, 150), "LOCKD", font=title_font, fill=GOLD_HI)
    d.text((64, 258), "THE ROOM", font=sub_font, fill=WHITE)
    d.text((64, 320), "カードを組み合わせ、", font=tag_font, fill=DIM)
    d.text((64, 360), "部屋の謎を解いて脱出せよ。", font=tag_font, fill=DIM)

    # A + B = C のモチーフ（絵文字はPILで色付き描画できないため文字で表現）
    chip_font = load_font(30)
    cy = 428
    d.text((64, cy), "針金 ＋ 木の棒 ＝ 開錠ピック   ── 脱出ゲーム × デッキ構築",
           font=chip_font, fill=GOLD)

    img.save(f"{OUT}/feature_graphic.png")


make_icon_512()
make_feature()
print("store assets written:", os.listdir(OUT))
