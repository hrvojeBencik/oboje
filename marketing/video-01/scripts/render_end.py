"""Renders the 3 s end card -> build/end.mp4."""
from PIL import Image, ImageDraw

from common import (soft_glow, ACCENT, ACCENT_DARK, BG, BUILD, FPS, H, MUTED, ON_PARTNER, PARTNER, TEXT,
                    W, Writer, chime, ease_out, font, mix, paste_alpha, progress, silence,
                    write_wav)

DUR = 3.0


def avatar(letter, fill, ink, d=210):
    im = Image.new("RGBA", (d + 16, d + 16), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    dr.ellipse([0, 0, d + 15, d + 15], fill=(*BG, 255))          # ring cut-out
    dr.ellipse([8, 8, d + 7, d + 7], fill=(*fill, 255))
    f = font(int(d * 0.42), 800)
    w = f.getlength(letter)
    asc, desc = f.getmetrics()
    dr.text(((d + 16 - w) / 2, (d + 16 - asc - desc) / 2 + 4), letter, font=f, fill=ink)
    return im


def text_img(text, size, weight, color):
    f = font(size, weight)
    asc, desc = f.getmetrics()
    im = Image.new("RGBA", (int(f.getlength(text)) + 4, asc + desc + 8), (0, 0, 0, 0))
    ImageDraw.Draw(im).text((2, 4), text, font=f, fill=color)
    return im


def pill(text):
    f = font(46, 700)
    w = int(f.getlength(text)) + 110
    im = Image.new("RGBA", (w, 116), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, w - 1, 115], radius=58, fill=(*ACCENT, 255))
    asc, desc = f.getmetrics()
    d.text((55, (116 - asc - desc) / 2 + 2), text, font=f, fill=(255, 255, 255))
    return im


def main():
    a_me = avatar("A", ACCENT_DARK, (255, 255, 255))
    a_pa = avatar("L", PARTNER, ON_PARTNER)
    word = text_img("Oboje", 210, 900, TEXT)
    line = text_img("Lists & money for two.", 64, 600, MUTED)
    cta = pill("Free on the App Store & Google Play")

    track = silence(DUR)
    mix(track, chime(), 0.05)
    wav = BUILD / "end.wav"
    write_wav(wav, track)

    wr = Writer(BUILD / "end.mp4", wav)
    cy = 640
    glow = soft_glow([0, 400, W, 1500], 60)
    for f in range(int(DUR * FPS)):
        t = f / FPS
        fr = Image.new("RGBA", (W, H), (*BG, 255))
        fr.alpha_composite(glow)

        k = ease_out(progress(t, 0.0, 0.5))
        gap = int(150 + (1 - k) * 160)                     # avatars slide together
        paste_alpha(fr, a_me, (W / 2 - gap - a_me.width / 2 + 75, cy), k)
        paste_alpha(fr, a_pa, (W / 2 + gap - a_pa.width / 2 - 75, cy), k)

        k2 = ease_out(progress(t, 0.25, 0.5))
        paste_alpha(fr, word, ((W - word.width) / 2, cy + 280 + (1 - k2) * 40), k2)
        k3 = ease_out(progress(t, 0.5, 0.5))
        paste_alpha(fr, line, ((W - line.width) / 2, cy + 540 + (1 - k3) * 30), k3)
        k4 = ease_out(progress(t, 0.85, 0.45))
        paste_alpha(fr, cta, ((W - cta.width) / 2, cy + 720 + (1 - k4) * 30), k4)
        wr.write(fr)
    wr.close()
    print("wrote", BUILD / "end.mp4")


if __name__ == "__main__":
    main()
