"""Shared helpers: brand tokens, fonts, easing, captions, ffmpeg piping."""
from __future__ import annotations

import subprocess
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]          # marketing/video-01
REPO = ROOT.parents[1]                              # twogether_app
FONT = REPO / "assets/fonts/SchibstedGrotesk-Variable.ttf"
SCREENS = REPO / "store/screens/en"
BUILD = ROOT / "build"

W, H, FPS = 1080, 1920, 30
SR = 48000  # audio sample rate

# Brand tokens (design-system/tokens.json, dark theme leads)
BG = (7, 10, 20)
SURFACE = (18, 23, 39)
TEXT = (243, 245, 250)
MUTED = (141, 151, 176)
ACCENT = (31, 75, 255)
ACCENT_DARK = (68, 99, 255)
PARTNER = (255, 160, 92)
ON_PARTNER = (42, 18, 0)


def soft_glow(box, alpha: int, color=(31, 75, 255)) -> Image.Image:
    """Blurred cobalt glow layer, rendered once and reused per frame."""
    from PIL import ImageFilter
    small = Image.new("RGBA", (W // 4, H // 4), (*color, 0))
    ImageDraw.Draw(small).ellipse([v / 4 for v in box], fill=(*color, alpha))
    small = small.filter(ImageFilter.GaussianBlur(40))
    return small.resize((W, H), Image.BICUBIC)


def font(size: int, weight: int = 800) -> ImageFont.FreeTypeFont:
    f = ImageFont.truetype(str(FONT), size)
    f.set_variation_by_axes([weight])
    return f


def clamp01(x: float) -> float:
    return max(0.0, min(1.0, x))


def ease_out(x: float) -> float:
    x = clamp01(x)
    return 1 - (1 - x) ** 3


def ease_in_out(x: float) -> float:
    x = clamp01(x)
    return 4 * x ** 3 if x < 0.5 else 1 - (-2 * x + 2) ** 3 / 2


def progress(t: float, start: float, dur: float) -> float:
    return clamp01((t - start) / dur)


def lerp(a, b, k):
    return a + (b - a) * k


def wrap(text: str, f: ImageFont.FreeTypeFont, max_w: int) -> list[str]:
    words, lines, cur = text.split(), [], ""
    for w in words:
        trial = (cur + " " + w).strip()
        if f.getlength(trial) <= max_w or not cur:
            cur = trial
        else:
            lines.append(cur)
            cur = w
    lines.append(cur)
    return lines


def caption_image(text: str, size: int = 68, pill: bool = True) -> Image.Image:
    """White bold caption on a dark rounded pill, TikTok style, brand font."""
    f = font(size, 800)
    lines = wrap(text, f, 860)
    asc, desc = f.getmetrics()
    lh = int((asc + desc) * 1.08)
    tw = int(max(f.getlength(l) for l in lines))
    pad_x, pad_y = 44, 30
    img = Image.new("RGBA", (tw + pad_x * 2, lh * len(lines) + pad_y * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if pill:
        d.rounded_rectangle([0, 0, img.width - 1, img.height - 1], radius=36,
                            fill=(*BG, 225))
    for i, l in enumerate(lines):
        x = (img.width - f.getlength(l)) / 2
        d.text((x, pad_y + i * lh), l, font=f, fill=TEXT)
    return img


def paste_alpha(base: Image.Image, top: Image.Image, xy, alpha: float):
    if alpha <= 0:
        return
    if alpha < 1:
        top = top.copy()
        a = np.asarray(top.getchannel("A"), dtype=np.float32) * alpha
        top.putalpha(Image.fromarray(a.astype(np.uint8)))
    base.alpha_composite(top, (int(xy[0]), int(xy[1])))


class Writer:
    """Pipes RGB frames into ffmpeg and muxes a wav track."""

    def __init__(self, out: Path, wav: Path | None):
        cmd = ["ffmpeg", "-y", "-loglevel", "error",
               "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-"]
        if wav:
            cmd += ["-i", str(wav), "-c:a", "aac", "-b:a", "192k", "-shortest"]
        cmd += ["-c:v", "libx264", "-preset", "slow", "-crf", "16", "-pix_fmt", "yuv420p",
                "-movflags", "+faststart", str(out)]
        self.p = subprocess.Popen(cmd, stdin=subprocess.PIPE)

    def write(self, img: Image.Image):
        self.p.stdin.write(img.convert("RGB").tobytes())

    def close(self):
        self.p.stdin.close()
        if self.p.wait() != 0:
            raise SystemExit("ffmpeg failed")


# ---------- tiny sound design (synthesised, so no licensing questions) ----------

def silence(seconds: float) -> np.ndarray:
    return np.zeros(int(seconds * SR), dtype=np.float32)


def whoosh(dur=0.45, gain=0.22) -> np.ndarray:
    n = int(dur * SR)
    noise = np.random.default_rng(7).standard_normal(n).astype(np.float32)
    # moving low-pass: cheap one-pole filter with rising cutoff
    out = np.zeros(n, dtype=np.float32)
    acc = 0.0
    for i in range(n):
        a = 0.02 + 0.25 * (i / n)
        acc += a * (noise[i] - acc)
        out[i] = acc
    env = np.sin(np.linspace(0, np.pi, n)) ** 2
    return (out / (np.abs(out).max() + 1e-9) * env * gain).astype(np.float32)


def tick(freq=1900, dur=0.09, gain=0.28) -> np.ndarray:
    t = np.arange(int(dur * SR)) / SR
    env = np.exp(-t * 55)
    return (np.sin(2 * np.pi * freq * t) * env * gain).astype(np.float32)


def chime(gain=0.22) -> np.ndarray:
    out = silence(1.6)
    for k, (f, start) in enumerate([(880.0, 0.0), (1318.5, 0.12)]):
        t = np.arange(int(1.4 * SR)) / SR
        tone = (np.sin(2 * np.pi * f * t) + 0.3 * np.sin(4 * np.pi * f * t)) * np.exp(-t * 3.2)
        s = int(start * SR)
        out[s:s + len(t)] += (tone * gain).astype(np.float32)
    return out


def mix(track: np.ndarray, clip: np.ndarray, at: float):
    s = int(at * SR)
    e = min(len(track), s + len(clip))
    track[s:e] += clip[: e - s]


def write_wav(path: Path, mono: np.ndarray):
    import wave
    data = np.clip(mono, -1, 1)
    stereo = np.repeat((data * 32767).astype(np.int16)[:, None], 2, axis=1)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(stereo.tobytes())
