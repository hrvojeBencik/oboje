# Oboje brand mark

`oboje_mark.py` draws the mark (two open arcs) used for the app icon, the
Android adaptive foreground, the store icon and the launch screens. The
in-app version is `TwogetherLogoMark`, which uses the same geometry.

Final settings: stroke 100, scale 0.78, cobalt `#1F4BFF`, white mark.

Regenerate everything:

```
python3 - <<'PY'
import sys; sys.path.insert(0, 'tool/brand')
from oboje_mark import mark
mark(1024, 100, 0.78).convert('RGB').save('assets/icon/icon.png')
mark(1024, 100, 0.78, transparent=True).save('assets/icon/icon_foreground.png')
mark(512, 100, 0.78).convert('RGB').save('store/play-icon-512.png')
PY
dart run flutter_launcher_icons
```

Launch images (`ios/Runner/Assets.xcassets/LaunchImage.imageset`, Android
`mipmap-*/launch_mark.png`) are the transparent mark at 120 pt / 120 dp.
