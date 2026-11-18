# Empire

> A classic literary theme — inspired by Tschichold's Penguin
> Composition Rules. Rigorous, understated & timeless.
> Elegant serifs with a centered title page, clear hierarchy,
> hairline rules, and a nod to the Penguin orange.

This theme is part of the Asciidoctor Themekit package by Martin Fitzpatrick.
See here for more themes: https://www.martinfitzpatrick.com/asciidoctor-themekit/


## Target

- **Trim size:** 6in × 9in (US trade paperback) and digital PDF
- **Use:** literary fiction, essays, general trade
- **Fonts (bundled, in `fonts/`):**
  - **Gentium Book Plus** (OFL) — body *and* headings
  - Code uses the built-in **M+ 1mn** (no bundled code face — literary books
    rarely need one)

## Limitations

True drop caps aren't implemented — Asciidoctor PDF has no native dropcap
support. The classic feel is carried instead by the serif, the centered
title page, and the chapter rules.

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (or BOOK=yourfile.adoc)
make kdp          # print proof -> example-book-kdp.pdf (prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```
