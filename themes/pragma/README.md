# Pragma

> A practical, no-nonsense developer-book theme — inspired by the Pragmatic
> Bookshelf house style. Sturdy serif body, plain sans headings,
> prominent code, tip/note boxes, and a single muted brick-red accent.

This theme is part of the Asciidoctor Themekit package by Martin Fitzpatrick.
See here for more themes: https://www.martinfitzpatrick.com/asciidoctor-themekit/


## Target

- **Trim size:** 6in × 9in (US trade paperback) and digital PDF
- **Use:** technical / programming books
- **Fonts (bundled, in `fonts/`):**
  - **Cardo** (OFL) — tall serif for titles & headings (the Pragmatic look)
  - **Source Serif 4** (OFL) — body
  - **Inter** (OFL) — captions, UI, running content
  - **JetBrains Mono** (OFL) — code and inline code

## Limitations

Pragmatic's body face is close to **Charter/XCharter**, but that's distributed
as OTF/Type1 only (Prawn needs TTF), so Pragma uses Source Serif 4 for a
similar sturdy feel instead. Swap in a TTF Charter yourself if you convert one.

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (or BOOK=yourfile.adoc)
make kdp          # print proof -> example-book-kdp.pdf (prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```
