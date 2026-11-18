# Classic

> A traditional serif book theme, with justified text, generous
> leading, and a single warm-gold accent. A solid starting point for
> fiction and general-interest paperbacks.

This theme is part of the Asciidoctor Themekit package by Martin Fitzpatrick.
See here for more themes: https://www.martinfitzpatrick.com/asciidoctor-themekit/


## Target

- **Trim size:** 6in × 9in (US trade paperback)
- **Use:** paperback interior and digital PDF
- **Fonts:** built-in defaults — Noto Serif (body + headings), M+ 1mn (code).
  Swap in a custom serif (see *Font suggestions* below) for a distinctive look.

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (or BOOK=yourfile.adoc)
make kdp          # print proof -> example-book-kdp.pdf (prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```
