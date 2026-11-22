#!/usr/bin/env python3
"""Composes Oboje store screenshots and Play feature graphics from raw simulator captures.

Run from the repo root:  python3 tool/store/compose_screens.py [locale ...]
Reads  store/screens/<locale>/0N-<screen>.png and store/screenshots/captions.json.
Writes store/screenshots/appstore/<locale>/NN-<screen>.png   (1320x2868, RGB)
       store/screenshots/play/<locale>/NN-<screen>.png        (1080x1920, RGB)
       store/screenshots/play/<locale>/feature-graphic.png    (1024x500, RGB)
"""
import json, os, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tool", "brand"))
from oboje_mark import mark  # noqa: E402

FONT = os.path.join(ROOT, "assets", "fonts", "SchibstedGrotesk-Variable.ttf")
COBALT = (31, 75, 255)
GLOW = (86, 128, 255)
WHITE = (255, 255, 255)
SHADOW = (6, 14, 70)
BODY = (12, 14, 22)
EDGE = (70, 74, 92)


def font(size, weight):
    f = ImageFont.truetype(FONT, int(size))
    f.set_variation_by_axes([weight])
    return f


def wrap(text, f, max_w):
    lines, line = [], ""
    for word in text.split():
        t = (line + " " + word).strip()
        if f.getlength(t) <= max_w or not line:
            line = t
        else:
            lines.append(line)
            line = word
    lines.append(line)
    return lines


def fit_text(text, weight, max_w, start, minimum, max_lines):
    """Largest font (<= start) whose wrap fits max_lines and max_w; returns (font, lines)."""
    size = start
    while True:
        f = font(size, weight)
        lines = wrap(text, f, max_w)
        if len(lines) <= max_lines and all(f.getlength(l) <= max_w for l in lines):
            return f, lines
        if size <= minimum:
            return f, lines
        size -= 2


def background(w, h):
    bg = Image.new("RGB", (w, h), COBALT)
    glow = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(glow)
    cx, cy, r = w * 0.5, h * 0.22, w * 0.75
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=55)
    glow = glow.filter(ImageFilter.GaussianBlur(w * 0.18))
    return Image.composite(Image.new("RGB", (w, h), GLOW), bg, glow)


def phone(screen, width, ios):
    """Capture inside a phone body (RGBA, `width` wide), antialiased via 3x supersampling."""
    ss = 3
    W = width * ss
    bezel = round(W * 0.024)
    inner_w = W - 2 * bezel
    shot = screen.convert("RGB").resize((inner_w, round(screen.height * inner_w / screen.width)), Image.LANCZOS)
    H = shot.height + 2 * bezel
    outer_r = W * 0.15
    body = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(body)
    d.rounded_rectangle([0, 0, W - 1, H - 1], radius=outer_r, fill=EDGE)
    d.rounded_rectangle([W * 0.004, W * 0.004, W - 1 - W * 0.004, H - 1 - W * 0.004], radius=outer_r - W * 0.004, fill=BODY)
    mask = Image.new("L", shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, shot.width - 1, shot.height - 1], radius=outer_r - bezel, fill=255)
    body.paste(shot, (bezel, bezel), mask)
    cx, cy = W / 2, bezel + inner_w * 0.0235
    if ios:  # Dynamic Island
        pw, ph = inner_w * 0.275, inner_w * 0.083
        d.rounded_rectangle([cx - pw / 2, cy - ph / 2 + ph * 0.0, cx + pw / 2, cy + ph / 2], radius=ph / 2, fill=(0, 0, 0))
    else:  # punch-hole camera
        r = inner_w * 0.017
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(0, 0, 0))
    return body.resize((width, round(H / ss)), Image.LANCZOS)


def paste_with_shadow(canvas, device, xy, blur, offset, opacity=120):
    sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    alpha = device.getchannel("A").point(lambda v: v * opacity // 255)
    layer = Image.new("RGBA", device.size, SHADOW + (255,))
    layer.putalpha(alpha)
    sh.alpha_composite(layer, (xy[0] + offset[0], xy[1] + offset[1]))
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    canvas.alpha_composite(sh)
    canvas.alpha_composite(device, xy)


def screenshot(capture, headline, sub, size, ios):
    w, h = size
    canvas = background(w, h).convert("RGBA")
    pw = round(w * 0.80)
    device = phone(capture, pw, ios)
    top = round(h * (0.215 if ios else 0.23))
    # text block, vertically centred between the top margin and the phone
    zone_top, zone_bot = h * 0.045, top - h * 0.025
    hf, hl = fit_text(headline, 800, w * 0.84, w * 0.098, w * 0.06, 2)
    sf, sl = fit_text(sub, 500, w * 0.86, w * 0.039, w * 0.028, 2)
    h_lh, s_lh = hf.size * 1.08, sf.size * 1.3
    gap = w * 0.022
    block = len(hl) * h_lh + gap + len(sl) * s_lh
    y = zone_top + max(0, (zone_bot - zone_top - block) / 2)
    d = ImageDraw.Draw(canvas)
    for line in hl:
        d.text((w / 2, y + hf.size * 0.88), line, font=hf, fill=WHITE, anchor="ms")
        y += h_lh
    y += gap
    for line in sl:
        d.text((w / 2, y + sf.size * 0.9), line, font=sf, fill=(226, 234, 255), anchor="ms")
        y += s_lh
    paste_with_shadow(canvas, device, ((w - pw) // 2, top), w * 0.03, (0, round(w * 0.025)), 110)
    return canvas.convert("RGB")


def feature_graphic(home, tagline):
    w, h = 1024, 500
    canvas = background(w, h).convert("RGBA")
    # tilted phone crop on the right, bleeding off the bottom
    dev = phone(home, 330, False)
    dev = dev.rotate(12, resample=Image.BICUBIC, expand=True)
    paste_with_shadow(canvas, dev, (w - 330 - 30, 70), 18, (0, 12), 130)
    # mark + wordmark + tagline, left
    left, maxw = 70, 520
    m = mark(104, 100, 0.78, transparent=True)
    wf = font(96, 900)
    d = ImageDraw.Draw(canvas)
    wm_w = wf.getlength("Oboje")
    canvas.alpha_composite(m, (left - 6, 118))
    d.text((left + 104 + 14, 118 + 80), "Oboje", font=wf, fill=WHITE, anchor="ls")
    tf, tl = fit_text(tagline, 700, maxw + 40, 50, 30, 2)
    y = 292
    for line in tl:
        d.text((left, y + tf.size * 0.88), line, font=tf, fill=WHITE, anchor="ls")
        y += tf.size * 1.15
    return canvas.convert("RGB")


# Google Play shows at most 8 phone screenshots.
PLAY_MAX = 8


def main():
    cfg = json.load(open(os.path.join(ROOT, "store", "screenshots", "captions.json"), encoding="utf-8"))
    locales = sys.argv[1:] or list(cfg["locales"])
    out = os.path.join(ROOT, "store", "screenshots")
    for loc in locales:
        caps = cfg["locales"][loc]
        for store, sub, size, ios in (("appstore", "appstore", (1320, 2868), True), ("play", "play", (1080, 1920), False)):
            os.makedirs(os.path.join(out, store, loc), exist_ok=True)
            # The order can change, so last run's NN-<screen>.png files go.
            for old in os.listdir(os.path.join(out, store, loc)):
                if old[:2].isdigit() and old.endswith(".png"):
                    os.remove(os.path.join(out, store, loc, old))
        for i, name in enumerate(cfg["order"], start=1):
            src = Image.open(os.path.join(ROOT, "store", "screens", loc, cfg["source"][name] + ".png")).convert("RGB")
            hl, sub = caps[name]
            fn = "%02d-%s.png" % (i, name)
            screenshot(src, hl, sub, (1320, 2868), True).save(os.path.join(out, "appstore", loc, fn))
            if i <= PLAY_MAX:
                screenshot(src, hl, sub, (1080, 1920), False).save(os.path.join(out, "play", loc, fn))
        home = Image.open(os.path.join(ROOT, "store", "screens", loc, cfg["source"]["home"] + ".png")).convert("RGB")
        feature_graphic(home, caps["tagline"]).save(os.path.join(out, "play", loc, "feature-graphic.png"))
        print("done", loc)


if __name__ == "__main__":
    main()
