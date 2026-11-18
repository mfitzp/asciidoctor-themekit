# Dive

> A loud, playful, visual learning theme — inspired by
> O'Reilly's Head First series. Friendly sans body, chunky rounded headings,
> handwritten captions and labels, and big tinted callout boxes.

This theme is part of the Asciidoctor Themekit package by Martin Fitzpatrick.
See here for more themes: https://www.martinfitzpatrick.com/asciidoctor-themekit/

## Target

- **Trim size:** 6in × 9in (US trade paperback) and digital PDF
- **Use:** approachable tutorials, learn-by-doing books
- **Fonts (bundled, in `fonts/`):**
  - **Lato** (OFL) — body
  - **Permanent Marker** (Apache 2.0) — marker-pen headings & sidebar titles
  - **Luckiest Guy** (Apache 2.0) — chunky, extra-playful title
  - **Patrick Hand** (OFL) — handwritten captions and admonition labels
  - **Space Mono** (OFL) — code

## Limitations

Scribbled arrows, speech bubbles, and photo-collage effects aren't
replicable — the playful feel is conveyed instead through the marker and
handwriting fonts, and the tinted callout boxes.

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (or BOOK=yourfile.adoc)
make kdp          # print proof -> example-book-kdp.pdf (prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```
