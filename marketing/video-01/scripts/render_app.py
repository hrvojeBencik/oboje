"""Renders the app section (real screenshots, animated) -> build/app.mp4.

Story: Home shows "Luka ticked Milk", Groceries shows Milk in the cart,
Money shows who paid. Coordinates are in screenshot pixels (1206x2622).
"""
from __future__ import annotations

import math

import numpy as np
from PIL import Image, ImageDraw

from common import (soft_glow, ACCENT, BG, BUILD, FPS, H, SCREENS, W, Writer, caption_image, chime,
                    ease_in_out, ease_out, lerp, mix, paste_alpha, progress, silence,
                    tick, whoosh, write_wav)

DUR = 9.0
BEZEL = 34
SW, SH = 1206, 2622
PW, PH = SW + BEZEL * 2, SH + BEZEL * 2

# (screen file, highlight box in screen px, zoom scale, caption)
SCENES = [
    ("01-home.png", (49, 1660, 1160, 1838), 0.88, "Luka already bought it. 20 minutes ago."),
    ("03-shopping.png", (49, 1745, 1160, 1860), 0.88, "One list. Both phones. Always in sync."),
    ("04-money.png", (49, 481, 1160, 974), 0.84, "And who paid what, to the cent."),
]
# scene timing: (start, zoom_in_start, zoom_out_start)
TIMES = [(0.0, 0.85, 3.25), (3.25, 3.95, 6.05), (6.05, 6.7, 99)]
PUSH = 0.5        # push transition length
ZOOM = 0.85       # zoom-in duration
BASE_K = 0.62     # phone scale at rest
FOCUS_Y = 1130    # canvas y the highlight centre travels to when zoomed
CAP_Y = 250       # caption top


def load_screen(name: str) -> Image.Image:
    im = Image.open(SCREENS / name).convert("RGBA")
    assert im.size == (SW, SH), (name, im.size)
    return im


def phone_mask() -> Image.Image:
    m = Image.new("L", (SW, SH), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, SW - 1, SH - 1], radius=150, fill=255)
    return m


def spotlight(screen: Image.Image, box, amount: float, pulse: float) -> Image.Image:
    """Dim everything except box, draw an accent ring around it."""
    if amount <= 0:
        return screen
    out = screen.copy()
    shade = Image.new("RGBA", out.size, (*BG, int(150 * amount)))
    hole = Image.new("L", out.size, 255)
    x0, y0, x1, y1 = box
    ImageDraw.Draw(hole).rounded_rectangle([x0, y0, x1, y1], radius=44, fill=0)
    shade.putalpha(Image.fromarray(
        ((np.asarray(hole, dtype=np.float32) / 255) * 150 * amount).astype(np.uint8)))
    out.alpha_composite(shade)
    d = ImageDraw.Draw(out)
    grow = int(10 * pulse)
    ring_a = int(255 * amount)
    d.rounded_rectangle([x0 - 8 - grow, y0 - 8 - grow, x1 + 8 + grow, y1 + 8 + grow],
                        radius=50 + grow, outline=(*ACCENT, ring_a), width=9)
    return out


def tap_ripple(screen: Image.Image, center, k: float):
    """A soft finger-tap ripple, k in 0..1."""
    if k <= 0 or k >= 1:
        return
    layer = Image.new("RGBA", screen.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    r = 40 + 120 * ease_out(k)
    a = int(150 * (1 - k))
    cx, cy = center
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, a // 2),
              outline=(255, 255, 255, a), width=6)
    screen.alpha_composite(layer)


def screen_at(t: float, screens) -> Image.Image:
    """Screen content incl. push transitions and spotlight."""
    idx = max(i for i, (s, _, _) in enumerate(TIMES) if t >= s)
    start, zin, _ = TIMES[idx]
    name, box, _, _ = SCENES[idx]
    hl = ease_out(progress(t, zin + ZOOM * 0.6, 0.35))
    pulse = 0.5 + 0.5 * math.sin((t - zin) * 5.0) if hl > 0 else 0
    cur = spotlight(screens[idx], box, hl, pulse * 0.6)
    cx, cy = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
    tap_ripple(cur, (min(box[0] + 140, cx), cy), progress(t, zin + ZOOM * 0.55, 0.6))

    if idx > 0 and t < start + PUSH:
        k = ease_in_out(progress(t, start, PUSH))
        prev = screens[idx - 1]
        canvas = Image.new("RGBA", (SW, SH), (243, 245, 250, 255))
        canvas.alpha_composite(prev, (int(-SW * 0.3 * k), 0))
        dim = Image.new("RGBA", (SW, SH), (0, 0, 0, int(60 * k)))
        canvas.alpha_composite(dim)
        canvas.alpha_composite(cur, (int(SW * (1 - k)), 0))
        return canvas
    return cur


def camera(t: float):
    """Returns (scale, ox, oy): canvas = o + scale * phone_px."""
    idx = max(i for i, (s, _, _) in enumerate(TIMES) if t >= s)
    _, zin, zout = TIMES[idx]
    _, box, zk, _ = SCENES[idx]
    base_k = BASE_K
    base = (base_k, W / 2 - base_k * PW / 2, 470.0)
    fx = BEZEL + (box[0] + box[2]) / 2
    fy = BEZEL + (box[1] + box[3]) / 2
    zoomed = (zk, W / 2 - zk * fx, FOCUS_Y - zk * fy)
    k = ease_in_out(progress(t, zin, ZOOM)) * (1 - ease_in_out(progress(t, zout, 0.45)))
    # entrance: slide up from below
    enter = ease_out(progress(t, 0.0, 0.7))
    s, ox, oy = (lerp(a, b, k) for a, b in zip(base, zoomed))
    oy += (1 - enter) * 900
    return s, ox, oy


def caption_at(t: float, caps):
    for i, (start, _, _) in enumerate(TIMES):
        end = TIMES[i + 1][0] if i + 1 < len(TIMES) else 999
        if start <= t < end:
            k = ease_out(progress(t, start + 0.15, 0.35))
            out = 1 - ease_out(progress(t, end - 0.2, 0.2)) if end < 999 else 1
            return caps[i], k * out
    return None, 0


def main():
    BUILD.mkdir(exist_ok=True)
    screens = [load_screen(s[0]) for s in SCENES]
    caps = [caption_image(s[3]) for s in SCENES]
    mask = phone_mask()
    glow = soft_glow([-100, 800, W + 100, 2400], 70)

    # audio
    track = silence(DUR)
    mix(track, whoosh(0.6), 0.0)
    for i, (start, zin, _) in enumerate(TIMES):
        if i:
            mix(track, whoosh(0.45, 0.16), start)
        mix(track, tick(), zin + ZOOM * 0.55)
    wav = BUILD / "app.wav"
    write_wav(wav, track)

    wr = Writer(BUILD / "app.mp4", wav)
    n = int(DUR * FPS)
    for f in range(n):
        t = f / FPS
        frame = Image.new("RGBA", (W, H), (*BG, 255))
        # soft cobalt glow behind the phone
        frame.alpha_composite(glow)

        phone = Image.new("RGBA", (PW, PH), (0, 0, 0, 0))
        ImageDraw.Draw(phone).rounded_rectangle([0, 0, PW - 1, PH - 1], radius=180,
                                                fill=(28, 35, 56, 255))
        scr = screen_at(t, screens)
        phone.paste(scr, (BEZEL, BEZEL), mask)
        # dynamic island
        ImageDraw.Draw(phone).rounded_rectangle(
            [PW / 2 - 190, BEZEL + 34, PW / 2 + 190, BEZEL + 140], radius=60, fill=(0, 0, 0, 255))

        s, ox, oy = camera(t)
        pw, ph = int(PW * s), int(PH * s)
        scaled = phone.resize((pw, ph), Image.LANCZOS)
        _paste_clipped(frame, scaled, int(ox), int(oy))

        cap, a = caption_at(t, caps)
        if cap is not None:
            paste_alpha(frame, cap, ((W - cap.width) / 2, CAP_Y + (1 - a) * 30), a)
        wr.write(frame)
    wr.close()
    print("wrote", BUILD / "app.mp4")


def _paste_clipped(base: Image.Image, top: Image.Image, x: int, y: int):
    dx, dy = max(0, x), max(0, y)
    cx, cy = dx - x, dy - y
    cw = min(top.width - cx, base.width - dx)
    ch = min(top.height - cy, base.height - dy)
    if cw > 0 and ch > 0:
        base.alpha_composite(top.crop((cx, cy, cx + cw, cy + ch)), (dx, dy))


if __name__ == "__main__":
    main()
