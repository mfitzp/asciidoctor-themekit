# Patty

> Martin Fitzpatrick's custom book theme — a light, elegant serif layout with
> large right-aligned chapter-number openers and tinted, Montserrat-set
> admonitions/sidebars. Used for his published technical books.

This theme is part of the Asciidoctor Themekit package by Martin Fitzpatrick.
See here for more themes: https://www.martinfitzpatrick.com/asciidoctor-themekit/


## Target

- **Trim size:** 6in × 9in (US trade paperback) and digital PDF
- **Use:** technical / non-fiction books
- **Fonts (bundled, in `fonts/`):**
  - **Crimson Pro** (Light / SemiBold) — body + headings
  - **Montserrat** — admonitions, sidebars, buttons
  - **Source Code Pro** — code, listings, `kbd`

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (or BOOK=yourfile.adoc)
make kdp          # print proof -> example-book-kdp.pdf (prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```

