# Store listing, one file per language

`en.md` is the primary listing (English, U.S.), `hr.md` the Croatian one,
`common.md` holds everything that is not language specific (category,
privacy label, data safety, age rating, to-do before submitting).

To add a language copy `en.md` to `<code>.md` (`de.md`, `fr.md`, `es.md`,
`it.md`, `tr.md`, `pt.md`), translate the text and recompute the character
counts. Keep the same headings and tables so the files stay comparable.

Portuguese: the app's `pt` is Brazilian Portuguese, so its store listing is
"Portuguese (Brazil)" / `pt-BR` in App Store Connect and Play Console.

`en-GB.md` and `es-MX.md` are App Store only (no Google Play part) and exist for
search: see `docs/aso.md`. Update them together with `en.md` and `es.md`.

## Character limits (Unicode characters, spaces included)

| Store | Field | Limit |
|---|---|---|
| App Store | Name | 30 |
| App Store | Subtitle | 30 |
| App Store | Promotional text | 170 |
| App Store | Keywords | 100 (comma separated, no spaces, no word from name/subtitle) |
| App Store | Description | 4000 |
| App Store | What's New | 4000 (keep it under 500: the same block is Google Play's release notes) |
| Google Play | Title | 30 |
| Google Play | Short description | 80 |
| Google Play | Full description | 4000 |
