#!/usr/bin/env python3
"""Build the website's homepage (8 languages), feature pages and sitemap.

Sources: tool/site/home.template.html + locales/<lang>.json, guide.template.html + guides.json.
The Plus benefits come from the app's ARB files, so the site and the paywall list the same things.
Writes site/index.html, site/<lang>/index.html, site/<slug>/index.html and site/sitemap.xml.

    python3 tool/site/build_pages.py            write the pages
    python3 tool/site/build_pages.py --check    write nothing, exit 1 when a page is out of date
"""
import argparse
import html
import json
import re
import subprocess
import sys
from datetime import date
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
SITE = ROOT / "site"
BASE = "https://oboje.app"
LANGS = ["en", "hr", "de", "es", "fr", "it", "pt", "tr"]
HREFLANG = {"pt": "pt-BR"}
# AppIcons is left out: not released yet (kUnreleasedPlusFeatures in the app).
PLUS = ["Photos", "Scan", "Overview", "Budgets", "Receipts", "Goals", "Widgets", "PhoneCalendars"]
STORES = ["https://apps.apple.com/app/id6835644050",
          "https://play.google.com/store/apps/details?id=dev.hrvojebencik.oboje"]
STATIC = ["/support/", "/privacy/", "/terms/", "/delete-account/"]


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def path_of(lang):
    return "/" if lang == "en" else f"/{lang}/"


def plain(text):
    return html.unescape(re.sub(r"<[^>]+>", "", text))


def items(values):
    return "".join(f"<li>{v}</li>" for v in values)


def ld(data):
    text = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    return f'<script type="application/ld+json">\n{text}\n</script>'


def faq_html(faq):
    return "\n".join(f"<details><summary>{q}</summary><p>{a}</p></details>" for q, a in faq)


def faq_schema(faq, lang):
    return {"@type": "FAQPage", "inLanguage": lang, "mainEntity": [
        {"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": plain(a)}} for q, a in faq]}


def home_schema(t, lang):
    code = HREFLANG.get(lang, lang)
    shots = [f"{BASE}/img/{lang}/{s}.webp" for s in ("01-home", "03-shopping", "04-money", "07-calendar", "08-goal")]
    me = {"@type": "Person", "name": "Hrvoje Bencik"}
    return ld({"@context": "https://schema.org", "@graph": [
        {"@type": "Organization", "@id": f"{BASE}/#org", "name": "Oboje", "url": f"{BASE}/",
         "logo": f"{BASE}/icon-512.png", "email": "support@oboje.app", "founder": me,
         "sameAs": ["https://www.instagram.com/oboje.app/", "https://www.tiktok.com/@oboje.app",
                    "https://www.youtube.com/@obojeapp", *STORES]},
        {"@type": "WebSite", "@id": f"{BASE}/#site", "name": "Oboje", "url": f"{BASE}/",
         "publisher": {"@id": f"{BASE}/#org"}},
        {"@type": "MobileApplication", "@id": f"{BASE}/#app", "name": "Oboje", "operatingSystem": "iOS, Android",
         "applicationCategory": "ProductivityApplication", "description": t["app_desc"], "url": BASE + path_of(lang),
         "image": f"{BASE}/icon-512.png", "screenshot": shots, "installUrl": STORES,
         "inLanguage": [HREFLANG.get(x, x) for x in LANGS], "publisher": {"@id": f"{BASE}/#org"}, "author": me,
         "offers": [{"@type": "Offer", "name": n, "price": p, "priceCurrency": "EUR"} for n, p in
                    (("Free", "0"), ("Oboje Plus monthly (covers both people)", "3.99"),
                     ("Oboje Plus yearly (covers both people)", "29.99"))]},
        faq_schema(t["faq"], code)]})


def fill(template, values):
    """Replace {{key}} and {{key.0.name}}; a missing key is an error."""
    def one(match):
        value = values
        for part in match.group(1).split("."):
            value = value[int(part)] if isinstance(value, list) else value[part]
        return str(value)
    return re.sub(r"\{\{([\w.]+)\}\}", one, template)


def guide_links(guides):
    return "<ul>" + "".join(f'<li><a href="/{g["slug"]}/">{g["nav"]}</a></li>' for g in guides) + "</ul>\n"


def home(lang, template, guides):
    t = load(HERE / "locales" / f"{lang}.json")
    arb = load(ROOT / "lib" / "core" / "l10n" / f"app_{lang}.arb")
    plus = [t["plus_all"]] + [arb["plusBenefit" + k] for k in PLUS]
    if "plus_photos" in t:
        plus[1] = t["plus_photos"]
    alternates = [(HREFLANG.get(x, x), BASE + path_of(x)) for x in LANGS] + [("x-default", f"{BASE}/")]
    names = {x: load(HERE / "locales" / f"{x}.json")["name"] for x in LANGS}
    features = []
    for f in t["features"]:
        more = f.get("more")
        features.append({**f, "points": items(f["points"]),
                         "more": f'\n<p class="more"><a href="{more[0]}">{more[1]}</a></p>' if more else ""})
    values = {**t, "lang": lang, "url": BASE + path_of(lang), "home": path_of(lang),
              "hreflang": "\n".join(f'<link rel="alternate" hreflang="{c}" href="{u}">' for c, u in alternates),
              "schema": home_schema(t, lang),
              "fine": " · ".join(f"<span>{x}</span>" for x in t["fine"]),
              "features": features, "uses": items(t["uses"]), "free_items": items(t["free_items"]),
              "plus_items": items(plus), "faq": faq_html(t["faq"]),
              "guides": guide_links(guides) if lang == "en" else "",
              "langs": "".join(
                  f'<li><a href="{path_of(x)}" hreflang="{HREFLANG.get(x, x)}" lang="{HREFLANG.get(x, x)}"'
                  f'{" aria-current=" + chr(34) + "page" + chr(34) if x == lang else ""}>{names[x]}</a></li>'
                  for x in LANGS)}
    page = fill(template, values)
    return page.replace(f'<html lang="{lang}">', f'<html lang="{HREFLANG.get(lang, lang)}">', 1)


def guide(g, guides, template, en_home):
    url = f'{BASE}/{g["slug"]}/'
    body = []
    for s in g["sections"]:
        body.append(f'<h2>{s["h"]}</h2>')
        for tag in ("ol", "ul"):
            if tag in s:
                body.append(f"<{tag}>{items(s[tag])}</{tag}>")
        body += [f"<p>{p}</p>" for p in s.get("p", [])]
    stores = re.search(r'<div class="stores" data-stores>.*?</div>', en_home, re.S).group(0)
    mark = re.search(r'<svg viewBox="30 158 964 708".*?</svg>', en_home, re.S).group(0)
    analytics = re.search(r"<!-- Cloudflare Web Analytics -->.*?<!-- End Cloudflare Web Analytics -->", en_home, re.S).group(0)
    schema = ld({"@context": "https://schema.org", "@graph": [
        {"@type": "WebPage", "@id": url, "url": url, "name": g["h1"], "description": g["desc"], "inLanguage": "en",
         "isPartOf": {"@id": f"{BASE}/#site"}, "about": {"@id": f"{BASE}/#app"}},
        {"@type": "BreadcrumbList", "itemListElement": [
            {"@type": "ListItem", "position": 1, "name": "Oboje", "item": f"{BASE}/"},
            {"@type": "ListItem", "position": 2, "name": g["nav"], "item": url}]},
        faq_schema(g["faq"], "en")]})
    return fill(template, {**g, "url": url, "image": g["image"][0], "image_alt": g["image"][1], "schema": schema,
                           "body": "\n".join(body), "faq": faq_html(g["faq"]), "stores": stores, "mark": mark,
                           "analytics": analytics, "guides": guide_links(guides),
                           "related": items(f'<a href="/{o["slug"]}/">{o["h1"]}</a>' for o in guides if o is not g)})


def last_changed(path, changed):
    """Date for the sitemap: today for a page this run changes, else its last commit."""
    if not changed:
        out = subprocess.run(["git", "log", "-1", "--format=%cs", "--", str(path)], cwd=ROOT,
                             capture_output=True, text=True).stdout.strip()
        dirty = subprocess.run(["git", "status", "--porcelain", "--", str(path)], cwd=ROOT,
                               capture_output=True, text=True).stdout.strip()
        if out and not dirty:
            return out
    return date.today().isoformat()


def sitemap(pages):
    alternates = "".join(
        f'<xhtml:link rel="alternate" hreflang="{HREFLANG.get(x, x)}" href="{BASE}{path_of(x)}"/>' for x in LANGS)
    alternates += f'<xhtml:link rel="alternate" hreflang="x-default" href="{BASE}/"/>'
    homes = {path_of(x) for x in LANGS}
    rows = []
    for url_path in list(pages) + STATIC:
        file = SITE / url_path.strip("/") / "index.html"
        changed = url_path in pages and (not file.exists() or file.read_text(encoding="utf-8") != pages[url_path])
        rows.append(f"  <url><loc>{BASE}{url_path}</loc><lastmod>{last_changed(file, changed)}</lastmod>"
                    f"{alternates if url_path in homes else ''}</url>")
    return ('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
            'xmlns:xhtml="http://www.w3.org/1999/xhtml">\n' + "\n".join(rows) + "\n</urlset>\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="only report pages that are out of date")
    check = parser.parse_args().check
    guides = load(HERE / "guides.json")
    template = (HERE / "home.template.html").read_text(encoding="utf-8")
    pages = {path_of(x): home(x, template, guides) for x in LANGS}
    guide_template = (HERE / "guide.template.html").read_text(encoding="utf-8")
    for g in guides:
        pages[f'/{g["slug"]}/'] = guide(g, guides, guide_template, pages["/"])
    outputs = {} if check else {SITE / "sitemap.xml": sitemap(pages)}
    outputs.update({SITE / p.strip("/") / "index.html": text for p, text in pages.items()})
    stale = [f for f, text in outputs.items() if not f.exists() or f.read_text(encoding="utf-8") != text]
    for f in stale:
        print("out of date:" if check else "wrote", f.relative_to(ROOT))
        if not check:
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_text(outputs[f], encoding="utf-8")
    sys.exit(1 if check and stale else 0)


if __name__ == "__main__":
    main()
