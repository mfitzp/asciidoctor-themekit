# Rally

> A clean technical-reference theme — inspired by the classic
> O'Reilly "animal book" interior. Refined serif body, humanist-sans headings, a
> cool steel-blue accent, tidy code, and clear running heads.

This theme is part of the Asciidoctor Themekit package by Martin Fitzpatrick.
See here for more themes: https://www.martinfitzpatrick.com/asciidoctor-themekit/


## Target

- **Trim size:** 6in × 9in (US trade paperback) and digital PDF
- **Use:** technical references, documentation-style books
- **Fonts (bundled, in `fonts/`):**
  - **PT Serif** (OFL) — body
  - **Source Sans 3** (OFL) — headings, captions, UI, running content
  - **IBM Plex Mono** (OFL) — code and inline code

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (or BOOK=yourfile.adoc)
make kdp          # print proof -> example-book-kdp.pdf (prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```
