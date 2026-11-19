#!/usr/bin/env python3
"""Oboje iOS 27 App Store creative assets: product page header and per-locale search-results art.

Run from the repo root:  python3 tool/store/make_creative_assets.py [locale ...]
Writes store/screenshots/appstore/header-3840x1646.png            (no text, RGB)
       store/screenshots/appstore/<locale>/search-results-3840x2560.png (RGB)
"""
import json, os, sys
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import compose_screens as cs  # noqa: E402
from oboje_mark import mark  # noqa: E402

ROOT = cs.ROOT
OUT = os.path.join(ROOT, "store", "screenshots", "appstore")
CAPTIONS = os.path.join(ROOT, "store", "screenshots", "captions.json")
LOCALES = ["en", "hr", "de", "fr", "es", "it", "tr", "pt"]


def cap(locale, name):
    return Image.open(os.path.join(ROOT, "store", "screens", locale, name)).convert("RGBA")


def bg(w, h, cx, cy, r, strength=70):
    base = Image.new("RGB", (w, h), cs.COBALT)
    glow = Image.new("L", (w, h), 0)
    ImageDraw.Draw(glow).ellipse([cx - r, cy - r, cx + r, cy + r], fill=strength)
    glow = glow.filter(ImageFilter.GaussianBlur(r * 0.55))
    return Image.composite(Image.new("RGB", (w, h), cs.GLOW), base, glow).convert("RGBA")


def add_mark(canvas, size, xy, opacity):
    m = mark(size, 100, 0.78, transparent=True).convert("RGBA")
    a = m.getchannel("A").point(lambda v: v * opacity // 255)
    m.putalpha(a)
    canvas.alpha_composite(m, xy)


def tilted(device, angle):
    return device.rotate(angle, resample=Image.BICUBIC, expand=True)


def header(locale="en"):
    w, h = 3840, 1646
    c = bg(w, h, w * 0.5, h * 0.45, 1500, 80)
    add_mark(c, 1900, (w // 2 - 950, h // 2 - 880), 22)
    pw = 600
    specs = [("07-calendar.png", -9, w // 2 - 800, 560), ("04-money.png", 9, w // 2 + 210, 560),
             ("01-home.png", 0, w // 2 - pw // 2, 500)]
    for name, ang, x, y in specs:
        dev = cs.phone(cap(locale, name), pw, True)
        if ang:
            dev = tilted(dev, ang)
            x -= (dev.width - pw) // 2
        cs.paste_with_shadow(c, dev, (x, y), 60, (0, 40), 130)
    return c.convert("RGB")


def search(locale, headline, sub):
    w, h = 3840, 2560
    c = bg(w, h, w * 0.68, h * 0.45, 1400, 75)
    add_mark(c, 1500, (2400, 1050), 20)
    # phones on the right, bleeding off the bottom
    back = cs.phone(cap(locale, "04-money.png"), 700, True)
    back = tilted(back, 7)
    cs.paste_with_shadow(c, back, (2040, 980), 50, (0, 30), 120)
    front = cs.phone(cap(locale, "01-home.png"), 760, True)
    cs.paste_with_shadow(c, front, (2244, 790), 60, (0, 40), 140)
    # text block on the left, inside the safe area
    d = ImageDraw.Draw(c)
    left, maxw = 836, 1100
    hf, hl = cs.fit_text(headline, 800, maxw, 250, 150, 3)
    sf, sl = cs.fit_text(sub, 500, maxw - 60, 90, 60, 3)
    hlh, slh = hf.size * 1.06, sf.size * 1.28
    gap = 70
    block = len(hl) * hlh + gap + len(sl) * slh
    y = 765 + (1030 - block) / 2
    for line in hl:
        d.text((left, y + hf.size * 0.88), line, font=hf, fill=cs.WHITE, anchor="ls")
        y += hlh
    y += gap
    for line in sl:
        d.text((left, y + sf.size * 0.9), line, font=sf, fill=(226, 234, 255), anchor="ls")
        y += slh
    return c.convert("RGB")


def main():
    locales = sys.argv[1:] or LOCALES
    caps = json.load(open(CAPTIONS, encoding="utf-8"))["locales"]
    os.makedirs(OUT, exist_ok=True)
    header().save(os.path.join(OUT, "header-3840x1646.png"), optimize=True)
    for loc in locales:
        os.makedirs(os.path.join(OUT, loc), exist_ok=True)
        hd, sb = caps[loc]["home"]
        search(loc, hd, sb).save(os.path.join(OUT, loc, "search-results-3840x2560.png"), optimize=True)
        print("done", loc)


if __name__ == "__main__":
    main()
