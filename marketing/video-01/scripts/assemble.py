"""Builds the final video: shot1 (AI) + app section + shot2 (AI) + end card.

Put the two AI clips at clips/shot1.mp4 and clips/shot2.mp4 (any size, vertical).
If one is missing, a labelled placeholder is used so the timing can be previewed.
Output: final/oboje-video-01.mp4 (1080x1920, 30 fps, H.264 + AAC).
"""
from __future__ import annotations

import json
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw

from common import BUILD, H, MUTED, ROOT, SURFACE, TEXT, W, caption_image, font

CLIPS = ROOT / "clips"
FINAL = ROOT / "final"

# name, caption, start in clip, length
SHOTS = {
    "shot1": ("Did we already buy milk?", 0.3, 3.6),
    "shot2": ("No more double milk.", 0.6, 3.2),
}
CAP_Y = 250


def run(cmd):
    subprocess.run(cmd, check=True)


def has_audio(path: Path) -> bool:
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a", "-show_entries",
                          "stream=index", "-of", "json", str(path)],
                         capture_output=True, text=True, check=True).stdout
    return bool(json.loads(out).get("streams"))


def placeholder(name: str, label: str) -> Path:
    img = Image.new("RGB", (W, H), SURFACE)
    d = ImageDraw.Draw(img)
    for i, (txt, size, col) in enumerate([(f"{name}.mp4", 80, TEXT),
                                          ("AI clip from Flow goes here", 48, MUTED),
                                          (label, 44, MUTED)]):
        f = font(size, 700)
        d.text(((W - f.getlength(txt)) / 2, 860 + i * 110), txt, font=f, fill=col)
    png = BUILD / f"{name}-placeholder.png"
    img.save(png)
    out = BUILD / f"{name}-placeholder.mp4"
    run(["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-i", str(png),
         "-f", "lavfi", "-i", "anullsrc=r=48000:cl=stereo", "-t", "5",
         "-c:v", "libx264", "-pix_fmt", "yuv420p", "-r", "30", "-c:a", "aac", "-shortest", str(out)])
    return out


def main():
    BUILD.mkdir(exist_ok=True)
    FINAL.mkdir(exist_ok=True)
    for need in ("app.mp4", "end.mp4"):
        if not (BUILD / need).exists():
            raise SystemExit(f"build/{need} missing: run render_app.py and render_end.py first")

    inputs, chains, labels = [], [], []
    using_placeholder = False
    segs = [("shot1",), ("app",), ("shot2",), ("end",)]
    for i, (seg,) in enumerate(segs):
        if seg in SHOTS:
            cap_text, ss, dur = SHOTS[seg]
            src = CLIPS / f"{seg}.mp4"
            if not src.exists():
                src = placeholder(seg, cap_text)
                using_placeholder = True
                ss = 0
            cap = BUILD / f"{seg}-caption.png"
            caption_image(cap_text, size=74).save(cap)
            vi = _count(inputs)
            ci = vi + 1
            inputs += ["-ss", f"{ss}", "-t", f"{dur}", "-i", str(src), "-loop", "1", "-t", f"{dur}", "-i", str(cap)]
            chains.append(
                f"[{vi}:v]scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},"
                f"fps=30,setsar=1,setpts=PTS-STARTPTS[b{i}];"
                f"[{ci}:v]format=rgba,fade=in:st=0.15:d=0.3:alpha=1[c{i}];"
                f"[b{i}][c{i}]overlay=x=(W-w)/2:y={CAP_Y}:shortest=1,format=yuv420p[v{i}]")
            if has_audio(src):
                chains.append(f"[{vi}:a]aresample=48000,aformat=channel_layouts=stereo,"
                              f"atrim=0:{dur},asetpts=PTS-STARTPTS[a{i}]")
            else:
                inputs += ["-f", "lavfi", "-t", f"{dur}", "-i", "anullsrc=r=48000:cl=stereo"]
                chains.append(f"[{_last(inputs)}:a]anull[a{i}]")
        else:
            vi = _count(inputs)
            inputs += ["-i", str(BUILD / f"{seg}.mp4")]
            chains.append(f"[{vi}:v]fps=30,setsar=1,format=yuv420p,setpts=PTS-STARTPTS[v{i}]")
            chains.append(f"[{vi}:a]aresample=48000,aformat=channel_layouts=stereo,asetpts=PTS-STARTPTS[a{i}]")
        labels.append(f"[v{i}][a{i}]")

    graph = ";".join(chains) + ";" + "".join(labels) + f"concat=n={len(segs)}:v=1:a=1[v][a];" \
        "[a]loudnorm=I=-14:TP=-1.5:LRA=11[an]"
    out = FINAL / ("oboje-video-01-PREVIEW.mp4" if using_placeholder else "oboje-video-01.mp4")
    run(["ffmpeg", "-y", "-loglevel", "error", *inputs, "-filter_complex", graph,
         "-map", "[v]", "-map", "[an]", "-c:v", "libx264", "-preset", "slow", "-crf", "17",
         "-pix_fmt", "yuv420p", "-r", "30", "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
         "-movflags", "+faststart", str(out)])
    print("wrote", out)


def _count(inputs: list[str]) -> int:
    return inputs.count("-i")


def _last(inputs: list[str]) -> int:
    return inputs.count("-i") - 1


if __name__ == "__main__":
    main()
