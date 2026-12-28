---
title: Make oboje.app findable in 8 languages
status: doing
size: L
agent: orchestrator
blocked-by: 0004
spec:
---

## Goal
Search Console (17-26 Dec 2026): 96 impressions, 0 clicks, and only for the name "oboje". The site has one page about the product, in English, with facts older than 1.1. Give Google and AI assistants correct pages for what people search, in every app language.

## Done when
- [x] Homepage in 8 languages with hreflang, localized screenshots and link previews.
- [x] Feature pages: `/shared-shopping-list/`, `/shared-expenses/`, `/shared-calendar/`.
- [x] Texts match 1.1.1 (start without an account, scanning, budgets, two-way calendar sync).
- [x] Favicon, 404 page, self-hosted font.
- [ ] Deployed, only after 1.1.1 is live on Google Play (the texts promise starting without an account).
- [ ] New URLs submitted in Search Console; numbers checked four weeks later.

## Notes
- Edit `tool/site/` (templates, `locales/*.json`, `guides.json`), then run `python3 tool/site/build_pages.py`. Never edit the built pages by hand.
- No split-by-income calculator: in en, de, es and hr the first page of Google already holds several rival apps with the same free calculator (checked 28 Dec 2026).
