# Asciidoctor Themekit — Themes

This folder contains eight paperback/digital book themes for [Asciidoctor PDF](https://docs.asciidoctor.org/pdf-converter/latest/), each inspired by classic technical book designs. Each theme is a self-contained folder with styling, fonts, and a starter book included.

* **Classic** - Simple serif book, gold accent.
* **Pragma** - Two-tone with tall Serifs and solid lines, inspired by Pragmatic Bookshelf books.
* **Rally** - Right-aligned kickers and horizontal rules, inspired by O'Reilly books.
* **Steam** - Giant industrial titles, inspired by No Starch books.
* **Empire** - Centered, literary, monochrome, inspired by Penguin Classics books.
* **Tufty** - Minimal, wide margins, clean serif and paper, inspired by Edward Tufte.
* **Dive** - Playful, hand-drawn energy, inspired by Head First O'Reilly books.
* **Patty** - Large chapter headers, classic serif, inspired by my own books.


## Requirements

You'll need a working **Asciidoctor PDF** install with `asciidoctor-pdf` on your
PATH (install with `gem install asciidoctor-pdf`, or via Bundler). Each theme
bundles its own custom fonts, so no extra font installation is needed.

## Quick start

Each `themes/<name>/` folder contains:

| File | What it is |
|------|------------|
| `<name>-theme.yml` | The theme itself (screen/digital) |
| `<name>-kdp-theme.yml` | Print variant — pure black text, white page, for Amazon KDP and similar print-on-demand |
| `extensions.rb` | Theme-extensions for elements that can't be expressed in YAML (chapter openers, title page, etc.) |
| `fonts/` | Bundled custom fonts + licenses (`fonts/LICENSES/`) |
| `cover.svg` | A sample cover in the theme's style — replace with your own |
| `example-book.adoc` | **Start here** — a minimal starter book with the correct attributes already set |
| `README.md` | Notes on this specific theme's design and fonts |

### 1. Start your book

Copy the theme folder's `example-book.adoc` properties to your own working file (e.g. `book.adoc`) and start writing. It has `:doctype: book` and any attributes the theme needs to look correct. See [Attributes some themes
need](#attributes-some-themes-need) below for *why*.

### 2. Render the screen / digital PDF

From inside the theme folder:

```sh
asciidoctor-pdf \
  -a pdf-theme=<name> \
  -a pdf-themesdir=. \
  -a pdf-fontsdir=fonts \
  -r ./extensions.rb \
  book.adoc
```

### 3. Render the print / KDP proof

Use the `-kdp` theme variant, plus `media=prepress` (double-sided layout,
blank pages so chapters start on a right-hand page) and `rouge-style=bw`
(grayscale code highlighting):

```sh
asciidoctor-pdf \
  -a pdf-theme=<name>-kdp \
  -a pdf-themesdir=. \
  -a pdf-fontsdir=fonts \
  -a media=prepress \
  -a rouge-style=bw \
  -r ./extensions.rb \
  -o book-kdp.pdf \
  book.adoc
```

The resulting PDF is ready to be uploaded to KDP as-is. KDP's own print pipeline converts color to grayscale for black-and-white interiors.
If you'd rather see an exact grayscale proof before uploading (so what you preview is what prints, including any photos/diagrams you've added), pipe the result through [Ghostscript](https://www.ghostscript.com/):

```sh
gs -sOutputFile=book-kdp-gray.pdf -sDEVICE=pdfwrite \
   -sColorConversionStrategy=Gray -dProcessColorModel=/DeviceGray \
   -dCompatibilityLevel=1.4 -dNOPAUSE -dBATCH book-kdp.pdf
```

## Attributes some themes need

Most themes work out of the box with AsciiDoc defaults. Some rely on specific
document attributes to look right. If required these attributes are set in the theme's `example-book.adoc`:

- **Patty, Tufty** — `:!chapter-signifier:`. Without it, the big
  chapter-number opener shows "Chapter 1" instead of just "1", and longer
  titles can wrap awkwardly into the number.
- **Empire, Tufty** — no `:source-highlighter:` and no `:icons: font`. Both
  themes deliberately render code in plain monochrome and admonitions with
  text labels (NOTE/TIP/WARNING) instead of icons, for a calmer, literary
  page. Setting either attribute will still work, but won't match the
  theme's intended look.

## About the included cover

`cover.svg` in each theme folder is a sample cover in the theme's
style. This is a placeholder, and not tied to your document title
(it won't update automatically). Use it as a reference for what's
possible, then replace `:front-cover-image:` in your book with your
own artwork.

## KDP margin calculator

Amazon KDP rejects a paperback if its inside (gutter) margin is below a
minimum that scales with final page count — but widening the margin reflows
your text, changing the page count, which can shift which minimum applies.
`kdp_margins.rb` (in this folder) looks up KDP's current minimums locally so
you can iterate without a render → upload → reject → re-render round trip:

```sh
ruby kdp_margins.rb --pages 240
ruby kdp_margins.rb --pages 240 --trim 6x9 --paper cream --bleed
ruby kdp_margins.rb --pages 240 --buffer 0.0625   # add a safety margin
```

It prints the minimum inside/outside margins and a ready-to-paste `page:`
block for your theme's `-kdp-theme.yml`, plus (since paper type affects this
instead) the spine width and full cover size. Run `ruby kdp_margins.rb --help`
for all options.

## Font licensing

Every bundled font is open-licensed (OFL, MIT, or Apache 2.0 — see each
`fonts/LICENSES/` folder) and safe to use in a published book. If you
redistribute a theme's fonts outside of your rendered PDF (for example,
sharing the raw `.ttf` files), keep the matching license file with them.
