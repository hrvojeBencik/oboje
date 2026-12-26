#!/usr/bin/env python3
"""Oboje Google Play publisher.

  publish_play.py listings [--dry-run] [--no-review]   text, images, contact details
  publish_play.py screenshots [--dry-run] [--no-review] phone screenshots and feature graphic only
  publish_play.py release <aab> [--track internal] [--dry-run]

Each run uses a single edit, committed at the end. --no-review saves the changes in Play Console
without sending them for review (send them from Publishing overview when ready).
"""
import glob, os, re, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import play

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
LANGS = {"en": "en-US", "hr": "hr", "de": "de-DE", "fr": "fr-FR", "es": "es-ES", "it": "it-IT", "tr": "tr-TR", "pt": "pt-BR"}


def app_version():
    """The version name from pubspec.yaml (`1.1.0+12` -> `1.1.0`)."""
    m = re.search(r"^version:\s*([^+\s]+)", open(os.path.join(ROOT, "pubspec.yaml"), encoding="utf-8").read(), re.M)
    return m.group(1)


def release_notes():
    """Each language's "What's New in <version>" block ("1.1" for 1.1.0, "1.1.1" for 1.1.1) from store/listing/<code>.md (Play allows 500)."""
    short = re.sub(r"^(\d+\.\d+)\.0$", r"\1", app_version())
    notes = {}
    for code, lang in LANGS.items():
        text = open(os.path.join(ROOT, "store", "listing", code + ".md"), encoding="utf-8").read()
        m = re.search(r"\*\*What's New in %s\*\*[^\n]*\n\n```\n(.*?)\n```" % re.escape(short), text, re.S)
        if not m:
            sys.exit("no \"What's New in %s\" block in %s.md" % (short, code))
        if len(m.group(1).strip()) > 500:
            sys.exit("What's New in %s.md is over Play's 500 characters" % code)
        notes[lang] = m.group(1).strip()
    return notes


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


def finish(edit, dry, no_review=False):
    if dry:
        print("dry run validate:", play.call("POST", "/edits/%s:validate" % edit))
        play.call("DELETE", "/edits/" + edit)
        return
    query = "?changesNotSentForReview=true" if no_review else ""
    r = play.call("POST", "/edits/%s:commit%s" % (edit, query))
    if "http_error" in r:
        print("COMMIT FAILED: HTTP %s\n%s" % (r["http_error"], r["body"]))
        raise SystemExit(1)
    print("committed:", r.get("id"))


def listings(dry, no_review=False, images_only=False):
    problems = []
    data = {}
    for code, lang in LANGS.items():
        title, short, full = parse(code)
        for name, v, lim in (("title", title, 30), ("short", short, 80), ("full", full, 4000)):
            if len(v) > lim:
                problems.append("%s %s: %d > %d" % (lang, name, len(v), lim))
        shots = sorted(glob.glob(os.path.join(ROOT, "store/screenshots/play", code, "[0-9][0-9]-*.png")))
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

    if any(len(v[3]) > 8 for v in data.values()):
        print("Play takes at most 8 phone screenshots, nothing uploaded")
        raise SystemExit(1)
    edit = ok(play.call("POST", "/edits", {}), "edit")["id"]
    if images_only:
        for lang, (_, _, _, shots, fg) in data.items():
            for kind in ("phoneScreenshots", "featureGraphic"):
                ok(play.call("DELETE", "/edits/%s/listings/%s/%s" % (edit, lang, kind)), "deleteall %s %s" % (lang, kind))
            for s in shots:
                raw = open(s, "rb").read()
                ok(play.call("POST", "/edits/%s/listings/%s/phoneScreenshots?uploadType=media" % (edit, lang), raw=raw,
                             ctype="image/png", base=play.UPLOAD), "%s %s" % (lang, s))
            raw = open(fg, "rb").read()
            ok(play.call("POST", "/edits/%s/listings/%s/featureGraphic?uploadType=media" % (edit, lang), raw=raw,
                         ctype="image/png", base=play.UPLOAD), "%s feature graphic" % lang)
            print("  %s: %d screenshots, feature graphic" % (lang, len(shots)))
        finish(edit, dry, no_review)
        return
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
    finish(edit, dry, no_review)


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
        "name": "%s (%s)" % (app_version(), vc), "status": "completed", "versionCodes": [str(vc)],
        "releaseNotes": [{"language": l, "text": t} for l, t in release_notes().items()]}]}), "track")
    finish(edit, dry)


if __name__ == "__main__":
    a = sys.argv[1:]
    dry = "--dry-run" in a
    no_review = "--no-review" in a
    a = [x for x in a if x not in ("--dry-run", "--no-review")]
    if a and a[0] == "listings":
        listings(dry, no_review)
    elif a and a[0] == "screenshots":
        listings(dry, no_review, images_only=True)
    elif a and a[0] == "release":
        track = a[a.index("--track") + 1] if "--track" in a else "internal"
        if track != "internal":
            raise SystemExit("only the internal track is allowed")
        release(os.path.expanduser(a[1]), track, dry)
    else:
        print(__doc__)
