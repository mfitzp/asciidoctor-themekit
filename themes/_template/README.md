# __THEME_NAME__

> One-line description of what this theme is for (genre, trim size, mood).

## Target

- **Trim size:** 6in × 9in (US trade paperback)
- **Use:** paperback interior and/or digital PDF
- **Fonts:** built-in defaults (Noto Serif / Noto Sans) — replace as desired

## Files

| File | Purpose |
|------|---------|
| `__THEME_NAME__-theme.yml` | Asciidoctor PDF theme (styling, geometry, fonts) |
| `extensions.rb` | Extended converter for page-positioning logic |
| `fonts/` | Bundled font files (if any) |

## Build your book

```sh
make build        # screen PDF  -> example-book.pdf (or BOOK=yourfile.adoc)
make kdp          # print proof -> example-book-kdp.pdf (prepress, color)
make kdp-gray     # same, flattened to true grayscale (needs Ghostscript)
```
