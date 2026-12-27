# ASO: how the store texts are chosen

Audit and rewrite for 1.1.1 (2026-12-27). Texts: `store/listing/`, image captions: `store/screenshots/captions.json`.

## What the audit found
- App Store (US), first 100 results: Oboje appears only for its own name, for none of the other terms checked (budget, expenses, shared lists, calendar, to-do).
- The live Google Play text was still the 1.0 one: it named "settle up" (removed) and only two languages.
- No ratings yet in the App Store.
- "Productivity for two": Google Play suggests no such search, and App Store results for it are big focus-timer apps. It is our message, not a search term.
- "Couples" on its own leads to games, lock screens and dating. "Shared ..." is what people type for what Oboje does.

## What people type (Google Play suggestions, 2026-12-27)
| Language | Terms used in our texts |
|---|---|
| en | shared grocery list, shared shopping list, shared to do list, shared expenses, shared budget app, shared calendar, savings goal tracker, budget for couples |
| hr | popis za kupnju, popis za kupovinu, popis obaveza, troškovi, kućni budžet, kalendar |
| de | gemeinsame / geteilte Einkaufsliste, Haushaltsbuch, gemeinsamer / geteilter Kalender, geteilte To-do-Liste |
| fr | liste de courses partagée, liste partagée, agenda partagé, budget couple, compte commun |
| es | lista de la compra compartida, lista compra, gastos compartidos, gastos en pareja, calendario compartido |
| it | lista della spesa condivisa, spese condivise, calendario condiviso, bilancio familiare |
| pt-BR | lista de compras compartilhada, controle de gastos, agenda compartilhada, casal financeiro |
| tr | alışveriş listesi, harcama takip, bütçe takip, ortak takvim, yapılacaklar listesi |

Big rivals hold the broad terms ("grocery list", "shared calendar": tens of thousands of ratings). Realistic first wins, where the median app in the US top ten has few ratings: couples expenses (4), shared expenses (2), couples to do list (19), household app (216).
Suggestions show that a term is searched, not how often. Real volumes need Apple Ads or a paid ASO tool.

## Rules
- Title and subtitle carry search terms. "Productivity for two" leads the description, Play's short description, the home screenshot and the feature graphic.
- App Store searches the name, subtitle and keyword field, not the description. Words combine only within one language, so never repeat a word across the three fields.
- Google Play has no keyword field: the title, short description and full description carry the terms, in plain sentences.
- "Couples" (`couple`, `paare`, ...) only in the hidden App Store keywords (`docs/adr/0006`).
- `en-GB` and `es-MX` exist only in the App Store. Apple searches `en-GB` in most of Europe next to the local language, and `es-MX` in the United States. Keep them in step with `en.md` and `es.md`, including What's New. They reuse the `en` and `es` screenshots.
- No competitor names, no "best" or "free" in titles.

## Measuring
Change keywords at most once per release and check four weeks later: App Store Connect → Analytics → Sources (App Store Search), Play Console → Store performance → search terms.

Rank check, in a browser console on any apps.apple.com page (about 20 requests a minute are allowed):

```js
const t = "shared expenses", c = "us";
const r = (await (await fetch(`https://itunes.apple.com/search?term=${encodeURIComponent(t)}&country=${c}&entity=software&limit=100`)).json()).results;
r.findIndex(a => a.trackId === 6835644050) + 1; // 0 = not in the first 100
```
