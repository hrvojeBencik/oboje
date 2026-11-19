#!/usr/bin/env python3
"""Oboje Google Play publisher.

  publish_play.py listings [--dry-run]                 text, images, contact details
  publish_play.py release <aab> [--track internal] [--dry-run]

Each run uses a single edit, committed at the end.
"""
import glob, os, re, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import play

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
LANGS = {"en": "en-US", "hr": "hr", "de": "de-DE", "fr": "fr-FR", "es": "es-ES", "it": "it-IT", "tr": "tr-TR", "pt": "pt-BR"}
NOTES = {"en-US": "First release of Oboje.", "hr": "Prvo izdanje Oboja.", "de-DE": "Erste Version von Oboje.",
         "fr-FR": "Première version d'Oboje.", "es-ES": "Primera versión de Oboje.", "it-IT": "Prima versione di Oboje.",
         "tr-TR": "Oboje'nin ilk sürümü.", "pt-BR": "Primeira versão do Oboje."}


def ok(r, what):
    if isinstance(r, dict) and "http_error" in r:
        print("ERROR %s: HTTP %s\n%s" % (what, r["http_error"], r["body"]))
        raise SystemExit(1)
    return r


def png_size(path):
    with open(path, "rb") as f:
        d = f.read(24)
    return struct.unpack(">II", d[16:24])


def parse(code):
    t = open(os.path.join(ROOT, "store/listing/%s.md" % code), encoding="utf-8").read()
    g = t[t.index("### Google Play"):]
    title = re.search(r"\| Title \|[^|]*\|[^|]*\|\s*(.+?)\s*\|", g).group(1)
    short = re.search(r"\| Short description \|[^|]*\|[^|]*\|\s*(.+?)\s*\|", g).group(1)
    full = re.search(r"\*\*Full description\*\*[^\n]*\n\n```\n(.*?)\n```", g, re.S).group(1).strip()
    return title, short, full


def finish(edit, dry):
    if dry:
        print("dry run validate:", play.call("POST", "/edits/%s:validate" % edit))
        play.call("DELETE", "/edits/" + edit)
        return
    r = play.call("POST", "/edits/%s:commit" % edit)
    if "http_error" in r:
        print("COMMIT FAILED: HTTP %s\n%s" % (r["http_error"], r["body"]))
        raise SystemExit(1)
    print("committed:", r.get("id"))


def listings(dry):
    problems = []
    data = {}
    for code, lang in LANGS.items():
        title, short, full = parse(code)
        for name, v, lim in (("title", title, 30), ("short", short, 80), ("full", full, 4000)):
            if len(v) > lim:
                problems.append("%s %s: %d > %d" % (lang, name, len(v), lim))
        shots = sorted(glob.glob(os.path.join(ROOT, "store/screenshots/play", code, "0*-*.png")))
        fg = os.path.join(ROOT, "store/screenshots/play", code, "feature-graphic.png")
        for s in shots:
            if png_size(s) != (1080, 1920):
                problems.append("%s: bad size %s" % (s, png_size(s)))
        if png_size(fg) != (1024, 500):
            problems.append("%s: bad size %s" % (fg, png_size(fg)))
        data[lang] = (title, short, full, shots, fg)
    icon = os.path.join(ROOT, "store/play-icon-512.png")
    if png_size(icon) != (512, 512):
        problems.append("icon size %s" % (png_size(icon),))
    if problems:
        print("Problems, nothing uploaded:\n  " + "\n  ".join(problems))
        raise SystemExit(1)

    edit = ok(play.call("POST", "/edits", {}), "edit")["id"]
    ok(play.call("PUT", "/edits/%s/details" % edit, {"defaultLanguage": "en-US", "contactEmail": "support@oboje.app",
                                                      "contactWebsite": "https://oboje.app"}), "details")
    def up(lang, kind, path):
        raw = open(path, "rb").read()
        ok(play.call("POST", "/edits/%s/listings/%s/%s?uploadType=media" % (edit, lang, kind), raw=raw,
                     ctype="image/png", base=play.UPLOAD), "%s %s %s" % (lang, kind, path))
    for lang, (title, short, full, shots, fg) in data.items():
        ok(play.call("PUT", "/edits/%s/listings/%s" % (edit, lang), {"language": lang, "title": title,
                     "shortDescription": short, "fullDescription": full}), "listing " + lang)
        for kind in ("phoneScreenshots", "featureGraphic", "icon"):
            ok(play.call("DELETE", "/edits/%s/listings/%s/%s" % (edit, lang, kind)), "deleteall %s %s" % (lang, kind))
        for s in shots:
            up(lang, "phoneScreenshots", s)
        up(lang, "featureGraphic", fg)
        up(lang, "icon", icon)
        print("  %s: text, %d screenshots, feature graphic, icon" % (lang, len(shots)))
    finish(edit, dry)


def release(aab, track, dry):
    edit = ok(play.call("POST", "/edits", {}), "edit")["id"]
    b = play.upload_resumable("/edits/%s/bundles" % edit, aab)
    if "http_error" in b:
        if "already" in b["body"].lower() and "version" in b["body"].lower():
            print("version code already exists, skipping:", b["body"][:300])
            play.call("DELETE", "/edits/" + edit)
            return
        ok(b, "upload bundle")
    vc = b["versionCode"]
    print("bundle versionCode", vc)
    ok(play.call("PUT", "/edits/%s/tracks/%s" % (edit, track), {"track": track, "releases": [{
        "name": "1.0.0 (%s)" % vc, "status": "completed", "versionCodes": [str(vc)],
        "releaseNotes": [{"language": l, "text": t} for l, t in NOTES.items()]}]}), "track")
    finish(edit, dry)


if __name__ == "__main__":
    a = sys.argv[1:]
    dry = "--dry-run" in a
    a = [x for x in a if x != "--dry-run"]
    if a and a[0] == "listings":
        listings(dry)
    elif a and a[0] == "release":
        track = a[a.index("--track") + 1] if "--track" in a else "internal"
        if track != "internal":
            raise SystemExit("only the internal track is allowed")
        release(os.path.expanduser(a[1]), track, dry)
    else:
        print(__doc__)
