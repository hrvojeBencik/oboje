#!/usr/bin/env python3
"""Pushes the Oboje App Store listing (metadata, review details, subscriptions, pricing) and screenshots
to App Store Connect. Never submits for review. Credentials: ~/.appfactory (see asc.py).

  publish_appstore.py metadata [--dry-run]     app info, categories, age rating, version texts, review details,
                                               pricing (only if none is set) and subscription localizations
  publish_appstore.py screenshots [--dry-run]  replaces the screenshots of the managed display type per locale
Idempotent: re-running updates existing records. Source: store/listing/*.md, store/screenshots/appstore/<code>/."""
import glob, hashlib, json, os, re, sys, urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import asc

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
APP_ID = "6835644050"
VERSION = "1.1.1"
DISPLAY_TYPE = "APP_IPHONE_67"  # the API has no APP_IPHONE_69; 1320x2868 is accepted as 67
LOCALES = {"en": "en-US", "hr": "hr", "de": "de-DE", "fr": "fr-FR", "es": "es-ES", "it": "it", "tr": "tr", "pt": "pt-BR",
           "en-GB": "en-GB", "es-MX": "es-MX"}
# App Store only locales for search (docs/aso.md): own listing file, screenshots and Plus text of the base language
BASE = {"en-GB": "en", "es-MX": "es"}
LIMITS = dict(name=30, subtitle=30, promo=170, description=4000, keywords=100)
PRIVACY = "https://oboje.app/privacy"
MARKETING = "https://oboje.app"
SUPPORT = "https://oboje.app/support"
COPYRIGHT = "2026 Hrvoje Bencik"
SUB_GROUP = "22592682"
SUB_NAME = "Oboje Plus"
SUB_DESC = {
    "en": "Budgets, photos, overview and more",
    "hr": "Budžeti, fotografije, pregled i više",
    "de": "Budgets, Fotos, Überblick und mehr",
    "fr": "Budgets, photos, aperçu et plus",
    "es": "Presupuestos, fotos, resumen y más",
    "it": "Budget, foto, panoramica e altro",
    "tr": "Bütçeler, fotoğraflar, genel bakış ve daha fazlası",
    "pt": "Orçamentos, fotos, visão geral e mais",
}
REVIEW_NOTES = """Oboje is a shared productivity app for two people.

Sign in with the email and password demo account (on the first screen tap "Sign in", then "Continue with email"). The demo account is already connected to a partner account and contains sample lists, expenses, a savings goal and calendar events. A new account also works on its own; inviting a partner is optional.

The app also works without an account: tap "Start without an account" on the first screen. Lists, money and calendar then work on the device only. An account is needed only for what depends on it: sharing a space with another person, and Oboje Plus, because one Plus subscription belongs to the shared space and unlocks the features on both people's phones.

Oboje Plus is an optional auto-renewing subscription that unlocks extra features for both partners. It can be bought from Settings > Oboje Plus.

Account deletion: Settings > Account > Delete account.

Contact: support@oboje.app
"""

DRY = "--dry-run" in sys.argv


def fail(what, r):
    sys.exit("FAILED %s: %s" % (what, json.dumps(r, ensure_ascii=False)[:1800]))


def bad(r):
    return "http_error" in r or "errors" in r


def get(path, what=None):
    r = asc.get(path)
    if bad(r):
        fail(what or path, r)
    return r


def write(method, path, body, what, soft=False):
    """Write call; in dry-run only prints. With soft=True returns the error response instead of exiting."""
    if DRY:
        print("  [dry-run] %s %s  (%s)" % (method, path, what))
        return {"data": {"id": "DRY", "attributes": {}}}
    r = asc.call(method, path, body)
    if bad(r):
        if soft:
            try:
                errs = json.loads(r.get("body", "{}")).get("errors", [])
                print("  WARN %s: %s" % (what, "; ".join(e.get("detail") or e.get("title", "") for e in errs)[:300]))
            except ValueError:
                print("  WARN %s: %s" % (what, str(r)[:300]))
            return r
        fail(what, r)
    return r


# ---------------------------------------------------------------- source content

def parse_listing(code):
    text = open(os.path.join(ROOT, "store", "listing", code + ".md"), encoding="utf-8").read()
    app_store = text.split("### Google Play")[0]

    def row(label):
        m = re.search(r"^\| %s \|[^|]*\|[^|]*\| (.*) \|$" % label, app_store, re.M)
        return m.group(1).strip().strip("`") if m else None

    desc = re.search(r"\*\*[^*\n]*\*\*[^\n]*\n\n```\n(.*?)\n```", app_store, re.S).group(1).strip()
    d = dict(name=row("Name"), subtitle=row("Subtitle"), promo=row("Promotional text"),
             keywords=row("Keywords"), description=desc)
    news = re.search(r"\*\*What's New in ([^*\n]+)\*\*[^\n]*\n\n```\n(.*?)\n```", app_store, re.S)
    short = re.sub(r"^(\d+\.\d+)\.0$", r"\1", VERSION)  # "1.1.0" -> "1.1", "1.1.1" stays
    if news and news.group(1).strip() == short:
        d["whats_new"] = news.group(2).strip()
        if len(d["whats_new"]) > 4000:
            sys.exit("TOO LONG %s.md What's New" % code)
    elif VERSION != "1.0":
        sys.exit("no \"What's New in %s\" block in %s.md" % (short, code))
    for k, limit in LIMITS.items():
        if not d.get(k):
            sys.exit("missing %s in %s.md" % (k, code))
        if len(d[k]) > limit:
            sys.exit("TOO LONG %s.md %s: %d > %d (fix the copy, nothing was truncated)" % (code, k, len(d[k]), limit))
    if ", " in d["keywords"]:
        sys.exit("keywords in %s.md contain a space after a comma" % code)
    return d


def listings():
    return {code: parse_listing(code) for code in LOCALES}


# ---------------------------------------------------------------- metadata

def app_info():
    infos = get("/v1/apps/%s/appInfos" % APP_ID, "appInfos")["data"]
    editable = [i for i in infos if i["attributes"].get("state") not in ("READY_FOR_DISTRIBUTION", "READY_FOR_SALE")]
    return (editable or infos)[0]["id"]


def app_level(info_id, data):
    # Content rights
    write("PATCH", "/v1/apps/" + APP_ID, {"data": {"type": "apps", "id": APP_ID, "attributes": {
        "contentRightsDeclaration": "DOES_NOT_USE_THIRD_PARTY_CONTENT"}}}, "content rights")
    # Categories
    write("PATCH", "/v1/appInfos/" + info_id, {"data": {"type": "appInfos", "id": info_id, "relationships": {
        "primaryCategory": {"data": {"type": "appCategories", "id": "PRODUCTIVITY"}},
        "secondaryCategory": {"data": {"type": "appCategories", "id": "LIFESTYLE"}}}}}, "categories")
    print("categories PRODUCTIVITY / LIFESTYLE, content rights set")
    # Name, subtitle, privacy URL per locale
    existing = {x["attributes"]["locale"]: x["id"] for x in get(
        "/v1/appInfos/%s/appInfoLocalizations?limit=200" % info_id)["data"]}
    for code, loc in LOCALES.items():
        d = data[code]
        # App Store Connect rejects narrow/no-break spaces in names (French "Oboje : ...")
        clean = lambda t: re.sub("[\u00a0\u202f]", " ", t)
        attrs = dict(name=clean(d["name"]), subtitle=clean(d["subtitle"]), privacyPolicyUrl=PRIVACY)
        if loc in existing:
            r = write("PATCH", "/v1/appInfoLocalizations/" + existing[loc], {"data": {
                "type": "appInfoLocalizations", "id": existing[loc], "attributes": attrs}}, "name " + loc, soft=True)
        else:
            r = write("POST", "/v1/appInfoLocalizations", {"data": {"type": "appInfoLocalizations",
                "attributes": dict(locale=loc, **attrs),
                "relationships": {"appInfo": {"data": {"type": "appInfos", "id": info_id}}}}}, "name " + loc, soft=True)
        if bad(r):
            print("  NAME PROBLEM %s: %s" % (loc, json.dumps(r, ensure_ascii=False)[:600]))
        else:
            print("  app info", loc, "ok")


AGE_ANSWERS = {
    "advertising": False, "gambling": False, "healthOrWellnessTopics": False, "lootBox": False,
    "messagingAndChat": False, "parentalControls": False, "unrestrictedWebAccess": False,
    "userGeneratedContent": False, "ageAssurance": False,
    "alcoholTobaccoOrDrugUseOrReferences": "NONE", "contests": "NONE", "gamblingSimulated": "NONE",
    "gunsOrOtherWeapons": "NONE", "horrorOrFearThemes": "NONE", "matureOrSuggestiveThemes": "NONE",
    "medicalOrTreatmentInformation": "NONE", "profanityOrCrudeHumor": "NONE",
    "sexualContentGraphicAndNudity": "NONE", "sexualContentOrNudity": "NONE",
    "violenceCartoonOrFantasy": "NONE", "violenceRealistic": "NONE",
    "violenceRealisticProlongedGraphicOrSadistic": "NONE",
}


def age_rating(info_id):
    decl = get("/v1/appInfos/%s/ageRatingDeclaration" % info_id, "age rating")["data"]
    attrs = dict(AGE_ANSWERS)
    # socialMedia only exists on newer API versions; send it only when the declaration reports the field
    if "socialMedia" in decl["attributes"]:
        attrs["socialMedia"] = False
    r = write("PATCH", "/v1/ageRatingDeclarations/" + decl["id"], {"data": {
        "type": "ageRatingDeclarations", "id": decl["id"], "attributes": attrs}}, "age rating", soft=True)
    if bad(r):
        print("  age rating rejected, retrying without fields the API does not know:", json.dumps(r)[:500])
        for e in r.get("body", "") and json.loads(r["body"]).get("errors", []):
            ptr = (e.get("source") or {}).get("pointer", "")
            k = ptr.rsplit("/", 1)[-1]
            attrs.pop(k, None)
        r = write("PATCH", "/v1/ageRatingDeclarations/" + decl["id"], {"data": {
            "type": "ageRatingDeclarations", "id": decl["id"], "attributes": attrs}}, "age rating retry")
    print("age rating set:", json.dumps(attrs))


def find_version():
    versions = get("/v1/apps/%s/appStoreVersions?filter[platform]=IOS&limit=20" % APP_ID, "versions")["data"]
    editable = ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED", "INVALID_BINARY")
    for v in versions:
        if v["attributes"]["versionString"] == VERSION and v["attributes"]["appStoreState"] in editable:
            return v["id"]
    for v in versions:
        if v["attributes"]["appStoreState"] in editable:
            return v["id"]
    r = write("POST", "/v1/appStoreVersions", {"data": {"type": "appStoreVersions", "attributes": {
        "platform": "IOS", "versionString": VERSION, "releaseType": "AFTER_APPROVAL"},
        "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}}, "create version")
    return r["data"]["id"]


def version_texts(vid, data):
    write("PATCH", "/v1/appStoreVersions/" + vid, {"data": {"type": "appStoreVersions", "id": vid,
        "attributes": {"copyright": COPYRIGHT}}}, "copyright")
    existing = {x["attributes"]["locale"]: x["id"] for x in get(
        "/v1/appStoreVersions/%s/appStoreVersionLocalizations?limit=200" % vid)["data"]}
    for code, loc in LOCALES.items():
        d = data[code]
        attrs = dict(description=d["description"], keywords=d["keywords"], promotionalText=d["promo"],
                     marketingUrl=MARKETING, supportUrl=SUPPORT)
        if d.get("whats_new"):  # the first version may not have What's New
            attrs["whatsNew"] = d["whats_new"]
        if loc in existing:
            write("PATCH", "/v1/appStoreVersionLocalizations/" + existing[loc], {"data": {
                "type": "appStoreVersionLocalizations", "id": existing[loc], "attributes": attrs}}, "version text " + loc)
        else:
            write("POST", "/v1/appStoreVersionLocalizations", {"data": {"type": "appStoreVersionLocalizations",
                "attributes": dict(locale=loc, **attrs),
                "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": vid}}}}},
                "version text " + loc)
        print("  version text", loc, "ok")


def review_details(vid):
    attrs = dict(contactFirstName="Hrvoje", contactLastName="Bencik", contactEmail="support@oboje.app",
                 demoAccountRequired=True, demoAccountName="review@oboje.app", demoAccountPassword="", notes=REVIEW_NOTES)
    assert len(REVIEW_NOTES) < 4000
    cur = get("/v1/appStoreVersions/%s/appStoreReviewDetail" % vid)["data"]
    if cur:
        del attrs["demoAccountPassword"]  # typed in App Store Connect by hand; an empty value would erase it
        r = write("PATCH", "/v1/appStoreReviewDetails/" + cur["id"], {"data": {
            "type": "appStoreReviewDetails", "id": cur["id"], "attributes": attrs}}, "review detail", soft=True)
    else:
        r = write("POST", "/v1/appStoreReviewDetails", {"data": {"type": "appStoreReviewDetails", "attributes": attrs,
            "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": vid}}}}},
            "review detail", soft=True)
    if bad(r):
        print("  REVIEW DETAIL PROBLEM:", json.dumps(r, ensure_ascii=False)[:800])
    else:
        print("review details ok")


def pricing():
    r = asc.get("/v1/appPriceSchedules/%s/manualPrices?limit=1" % APP_ID)
    if not bad(r) and r.get("data"):
        print("pricing already set, left as is")
        return
    pts = get("/v1/apps/%s/appPricePoints?filter[territory]=USA&limit=200" % APP_ID, "price points")["data"]
    free = [p for p in pts if float(p["attributes"]["customerPrice"]) == 0.0][0]["id"]
    write("POST", "/v1/appPriceSchedules", {
        "data": {"type": "appPriceSchedules", "relationships": {
            "app": {"data": {"type": "apps", "id": APP_ID}},
            "baseTerritory": {"data": {"type": "territories", "id": "USA"}},
            "manualPrices": {"data": [{"type": "appPrices", "id": "${p1}"}]}}},
        "included": [{"type": "appPrices", "id": "${p1}", "attributes": {"startDate": None},
                      "relationships": {"appPricePoint": {"data": {"type": "appPricePoints", "id": free}}}}]},
        "price schedule FREE")
    print("price schedule set to FREE (USA base)")


def availability():
    r = asc.get("/v1/apps/%s/appAvailabilityV2" % APP_ID)
    if not bad(r) and r.get("data"):
        print("availability already configured, left as is")
        return
    terr, url = [], "/v1/territories?limit=200"
    while url:
        page = get(url, "territories")
        terr += [t["id"] for t in page["data"]]
        url = page.get("links", {}).get("next")
    body = {"data": {"type": "appAvailabilities", "attributes": {"availableInNewTerritories": True},
            "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}},
                "territoryAvailabilities": {"data": [{"type": "territoryAvailabilities", "id": "${t%d}" % i}
                                                     for i in range(len(terr))]}}},
            "included": [{"type": "territoryAvailabilities", "id": "${t%d}" % i, "attributes": {"available": True},
                          "relationships": {"territory": {"data": {"type": "territories", "id": t}}}}
                         for i, t in enumerate(terr)]}
    write("POST", "/v2/appAvailabilities", body, "availability (%d territories)" % len(terr))
    print("availability set in %d territories" % len(terr))


def subscriptions():
    subs = get("/v1/subscriptionGroups/%s/subscriptions" % SUB_GROUP, "subscriptions")["data"]
    for s in subs:
        have = {x["attributes"]["locale"]: x["id"] for x in get(
            "/v1/subscriptions/%s/subscriptionLocalizations?limit=200" % s["id"])["data"]}
        for code, loc in LOCALES.items():
            desc = SUB_DESC[BASE.get(code, code)]
            assert len(desc) <= 55, desc
            attrs = dict(name=SUB_NAME, description=desc)
            if loc in have:
                if code == "en":
                    continue  # owner-created, leave it
                write("PATCH", "/v1/subscriptionLocalizations/" + have[loc], {"data": {
                    "type": "subscriptionLocalizations", "id": have[loc], "attributes": attrs}},
                    "sub loc %s %s" % (s["attributes"]["productId"], loc), soft=True)
            else:
                write("POST", "/v1/subscriptionLocalizations", {"data": {"type": "subscriptionLocalizations",
                    "attributes": dict(locale=loc, **attrs),
                    "relationships": {"subscription": {"data": {"type": "subscriptions", "id": s["id"]}}}}},
                    "sub loc %s %s" % (s["attributes"]["productId"], loc), soft=True)
        print("  subscription", s["attributes"]["productId"], "ok")
    have = {x["attributes"]["locale"]: x["id"] for x in get(
        "/v1/subscriptionGroups/%s/subscriptionGroupLocalizations?limit=200" % SUB_GROUP)["data"]}
    for loc in LOCALES.values():
        attrs = dict(name=SUB_NAME)
        if loc in have:
            continue  # name already set; Apple locks it while the group is in a submission
            write("PATCH", "/v1/subscriptionGroupLocalizations/" + have[loc], {"data": {
                "type": "subscriptionGroupLocalizations", "id": have[loc], "attributes": attrs}}, "group loc " + loc, soft=True)
        else:
            write("POST", "/v1/subscriptionGroupLocalizations", {"data": {"type": "subscriptionGroupLocalizations",
                "attributes": dict(locale=loc, **attrs),
                "relationships": {"subscriptionGroup": {"data": {"type": "subscriptionGroups", "id": SUB_GROUP}}}}},
                "group loc " + loc, soft=True)
    print("  subscription group localizations ok")


def metadata():
    data = listings()
    print("listing copy within limits for", ", ".join(data))
    # The version first: once an update is in preparation, App Store Connect opens a new, editable
    # app info next to the live (read-only) one, and categories, names and age rating go there.
    vid = find_version()
    print("version", VERSION, vid)
    info_id = app_info()
    app_level(info_id, data)
    age_rating(info_id)
    version_texts(vid, data)
    review_details(vid)
    pricing()
    availability()
    subscriptions()


# ---------------------------------------------------------------- screenshots

def upload_screenshot(set_id, path):
    data = open(path, "rb").read()
    r = write("POST", "/v1/appScreenshots", {"data": {"type": "appScreenshots",
        "attributes": {"fileName": os.path.basename(path), "fileSize": len(data)},
        "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": set_id}}}}}, "reserve", soft=True)
    if bad(r):
        return r
    if DRY:
        return r
    shot = r["data"]
    for op in shot["attributes"]["uploadOperations"]:
        chunk = data[op["offset"]:op["offset"] + op["length"]]
        req = urllib.request.Request(op["url"], data=chunk, method=op["method"],
                                     headers={h["name"]: h["value"] for h in op["requestHeaders"]})
        urllib.request.urlopen(req).read()
    r = asc.call("PATCH", "/v1/appScreenshots/" + shot["id"], {"data": {"type": "appScreenshots", "id": shot["id"],
        "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    if bad(r):
        fail("commit " + path, r)
    return r


def screenshots():
    global DISPLAY_TYPE
    vid = find_version()
    locs = {x["attributes"]["locale"]: x["id"] for x in get(
        "/v1/appStoreVersions/%s/appStoreVersionLocalizations?limit=200" % vid)["data"]}
    for code, loc in LOCALES.items():
        if loc not in locs:
            sys.exit("no version localization for %s; run metadata first" % loc)
        files = sorted(glob.glob(os.path.join(ROOT, "store", "screenshots", "appstore", BASE.get(code, code), "[0-9][0-9]-*.png")))
        sets = get("/v1/appStoreVersionLocalizations/%s/appScreenshotSets" % locs[loc])["data"]
        mine = [s for s in sets if s["attributes"]["screenshotDisplayType"] == DISPLAY_TYPE]
        if mine:
            set_id = mine[0]["id"]
            for sh in get("/v1/appScreenshotSets/%s/appScreenshots?limit=50" % set_id)["data"]:
                write("DELETE", "/v1/appScreenshots/" + sh["id"], None, "delete old screenshot")
        else:
            r = write("POST", "/v1/appScreenshotSets", {"data": {"type": "appScreenshotSets",
                "attributes": {"screenshotDisplayType": DISPLAY_TYPE},
                "relationships": {"appStoreVersionLocalization": {"data": {
                    "type": "appStoreVersionLocalizations", "id": locs[loc]}}}}}, "screenshot set", soft=True)
            if bad(r) and DISPLAY_TYPE == "APP_IPHONE_69":
                print("  APP_IPHONE_69 rejected, falling back to APP_IPHONE_67:", json.dumps(r)[:300])
                DISPLAY_TYPE = "APP_IPHONE_67"
                return screenshots()
            if bad(r):
                fail("screenshot set " + loc, r)
            set_id = r["data"]["id"]
        for f in files:
            r = upload_screenshot(set_id, f)
            if bad(r):
                fail("screenshot %s %s" % (loc, f), r)
        print("  screenshots", loc, len(files), "uploaded (%s)" % DISPLAY_TYPE)


if __name__ == "__main__":
    cmds = [a for a in sys.argv[1:] if not a.startswith("--")]
    if cmds[:1] == ["metadata"]:
        metadata()
    elif cmds[:1] == ["screenshots"]:
        screenshots()
    else:
        sys.exit(__doc__)
