"""Build the website's images from the store captures.

Writes site/img/<locale>/<screen>.webp (phone screens for the homepage) and
site/img/og-<locale>.png (1200x630 link-preview image).

Run from the app root:  python3 tool/site/build_images.py
Needs Pillow.
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tool", "brand"))
from oboje_mark import mark  # noqa: E402

SCREENS = ["01-home", "02-list", "03-shopping", "04-money", "05-overview",
           "07-calendar", "08-goal", "09-recurring", "10-templates"]
LOCALES = ["en", "hr", "de", "es", "fr", "it", "pt", "tr"]
# The other languages only get the screens their homepage shows.
HOME_SCREENS = ["01-home", "02-list", "03-shopping", "04-money", "07-calendar", "08-goal"]
WIDTH = 560  # shown at ~280 css px, so 2x for retina
FONT = os.path.join(ROOT, "assets", "fonts", "SchibstedGrotesk-Variable.ttf")
DARK = (7, 10, 20)
COBALT = (31, 75, 255)


def webp(src, dst):
    im = Image.open(src).convert("RGB")
    h = round(im.height * WIDTH / im.width)
    im.resize((WIDTH, h), Image.LANCZOS).save(dst, "WEBP", quality=82, method=6)


def rounded(im, radius):
    m = Image.new("L", im.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, im.width - 1, im.height - 1), radius, fill=255)
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (0, 0), m)
    return out


def phone(screen_path, height):
    shot = Image.open(screen_path).convert("RGB")
    w = round(shot.width * height / shot.height)
    shot = rounded(shot.resize((w, height), Image.LANCZOS), 34)
    bez = 10
    frame = Image.new("RGBA", (w + 2 * bez, height + 2 * bez), (0, 0, 0, 0))
    ImageDraw.Draw(frame).rounded_rectangle((0, 0, frame.width - 1, frame.height - 1), 44,
                                            fill=(24, 30, 52, 255), outline=(52, 62, 98, 255), width=2)
    frame.alpha_composite(shot, (bez, bez))
    return frame


def font(size, weight):
    f = ImageFont.truetype(FONT, size)
    try:
        f.set_variation_by_axes([weight])
    except Exception:
        pass
    return f


def og(locale, dst):
    W, H = 1200, 630
    im = Image.new("RGBA", (W, H), DARK + (255,))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((700, -200, 1400, 500), fill=COBALT + (70,))
    from PIL import ImageFilter
    im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(120)))

    logo = mark(96, 100, 0.78, transparent=True)
    im.alpha_composite(logo, (64, 64))
    d = ImageDraw.Draw(im)
    d.text((168, 88), "Oboje", font=font(44, 700), fill="white")
    with open(os.path.join(ROOT, "tool", "site", "locales", locale + ".json"), encoding="utf-8") as f:
        l1, l2 = json.load(f)["og_lines"]
    size = 58
    while max(d.textlength(t, font=font(size, 700)) for t in (l1, l2)) > 690:
        size -= 2  # keep clear of the phones
    d.text((70, 250), l1, font=font(size, 700), fill="white")
    d.text((70, 322), l2, font=font(size, 700), fill=(143, 168, 255))
    d.text((70, 440), "iPhone & Android  ·  oboje.app", font=font(28, 500), fill=(185, 194, 224))

    src = os.path.join(ROOT, "store", "screens", locale)
    back = phone(os.path.join(src, "04-money.png"), 560).rotate(6, resample=Image.BICUBIC, expand=True)
    front = phone(os.path.join(src, "03-shopping.png"), 560).rotate(-4, resample=Image.BICUBIC, expand=True)
    im.alpha_composite(back, (930, 70))
    im.alpha_composite(front, (780, 120))
    im.convert("RGB").save(dst, optimize=True)


def main():
    for loc in LOCALES:
        out = os.path.join(ROOT, "site", "img", loc)
        os.makedirs(out, exist_ok=True)
        for s in SCREENS if loc == "en" else HOME_SCREENS:
            webp(os.path.join(ROOT, "store", "screens", loc, s + ".png"), os.path.join(out, s + ".webp"))
        og(loc, os.path.join(ROOT, "site", "img", f"og-{loc}.png"))
        print("built", loc)


if __name__ == "__main__":
    main()
