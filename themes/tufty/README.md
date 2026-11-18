# Tufty

> An airy, scholarly, margin-rich theme — inspired by Edward
> Tufte's book designs. Humanist serif (Tufte's own ET Book), ragged-right text,
> a wide outer margin, a faint cream page, and understated hierarchy.

This theme is part of the Asciidoctor Themekit package by Martin Fitzpatrick.
See here for more themes: https://www.martinfitzpatrick.com/asciidoctor-themekit/


## Target

- **Trim size:** 6in × 9in (US trade paperback) and digital PDF
- **Use:** essays, scholarly and reference writing
- **Fonts (bundled, in `fonts/`):**
  - **ET Book** (MIT) — body *and* headings (Tufte's ETBembo revival)
  - Code uses the built-in **M+ 1mn**

## Limitations

Tufte's signature margin sidenotes can't be reproduced natively as
Asciidoctor PDF has no sidenote mechanism. Footnotes render at the foot of
the page instead; the wide outer margin keeps the airy feel.

> **Font licensing:** ET Book is distributed under the MIT License — verify it
> covers your commercial use before selling.

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (cream page)
make kdp          # print proof -> example-book-kdp.pdf (white page, prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```
