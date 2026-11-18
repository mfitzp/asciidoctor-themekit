# Steam

> An industrial maker/hacker theme — inspired by the No Starch
> Press house style. Sturdy serif body, bold **condensed** headings,
> burnt-orange accent, and heavy, confident code.

This theme is part of the Asciidoctor Themekit package by Martin Fitzpatrick.
See here for more themes: https://www.martinfitzpatrick.com/asciidoctor-themekit/


## Target

- **Trim size:** 6in × 9in (US trade paperback) and digital PDF
- **Use:** technical / maker / hacker books
- **Fonts (bundled, in `fonts/`):**
  - **Spectral** (OFL) — body
  - **Barlow Condensed** (OFL) — headings, labels, running content
  - **Space Mono** (OFL) — code and inline code

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (or BOOK=yourfile.adoc)
make kdp          # print proof -> example-book-kdp.pdf (prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```
