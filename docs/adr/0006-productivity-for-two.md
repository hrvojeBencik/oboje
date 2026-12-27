# 0006. Positioning: productivity for two, not a couples app

- Status: accepted
- Date: 2026-12-26

## Context
Until 1.1.0 the stores, the site and parts of the app presented Oboje as an app for couples. The owner finds that this sounds like a romantic app, while the product is practical: lists, money and dates.

## Decision
Oboje is "productivity for two", for any two people who share a home, money or plans. All public copy leads with that phrase, in each language's own wording, from release 1.1.1.

## Options considered
- Keep "for couples" — reads as romantic and leaves out roommates, family members and friends.
- Replace the word "partner" in the whole app — it is neutral in most of our languages. Changed only in Spanish, where "pareja" is romantic only.
- Rename the app — out of scope; the name means "both" and still fits.

## Consequences
- Wording: en "Productivity for two", hr "Produktivnost u dvoje", de "Produktiv zu zweit", fr "La productivité à deux", es "Productividad para dos", it "Produttività per due", pt "Produtividade a dois", tr "İki kişilik verimlilik".
- No hearts, "couples" or relationship talk in the UI, the stores or the site. Partners may be named as one example next to roommates, family and friends.
- "Couples" stays only in the hidden App Store keywords, because people search for it.
- The product does not change: a space still holds exactly two people. Code and database names (`partner`, `partnership`) stay.
- Amended 2026-12-27 (owner's choice): the store title and subtitle carry search terms ("Oboje: Shared Lists & Budget"), because nobody searches for "productivity for two". The phrase leads the store descriptions, the images and the site. See `docs/aso.md`.
- To reverse: restore the copy; nothing technical depends on it.
