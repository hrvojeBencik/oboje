#!/usr/bin/env bash
# Builds final/oboje-video-01.mp4 (or a -PREVIEW with placeholders if clips are missing).
# Needs: ffmpeg (brew install ffmpeg) and python3.
set -euo pipefail
cd "$(dirname "$0")"
if [ ! -x .venv/bin/python ]; then
  python3 -m venv .venv
  .venv/bin/pip install -q pillow numpy
fi
mkdir -p build final clips
.venv/bin/python scripts/render_app.py
.venv/bin/python scripts/render_end.py
.venv/bin/python scripts/assemble.py
