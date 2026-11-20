# Asciidoctor Themekit

A kit for building, testing, and packaging themes for
[Asciidoctor PDF](https://docs.asciidoctor.org/pdf-converter/latest/) — aimed at
publishing **paperback books** and **digital PDFs**.

It gives you:

1. **A comprehensive test document** (`test/master.adoc`) that exercises every
   AsciiDoc feature relevant to PDF output. Rendering it is a full visual
   regression surface for any theme.
2. **A theme authoring structure** (`themes/<name>/`) where each theme is a
   self-contained, zippable folder — a YAML theme file, an `extensions.rb`
   extended converter, and any custom fonts.
3. **A Makefile** to render, package, and scaffold themes.

## Requirements

- **Ruby** (3.x) with the gems in the `Gemfile`:

  ```sh
  bundle install
  ```

  This installs `asciidoctor-pdf`, `rouge` (syntax highlighting), `text-hyphen`
  (justified-text hyphenation), and `rubyzip` (packaging).

- **make** — GNU Make, for the task runner. (On Windows, install via
  [Git for Windows](https://gitforwindows.org/) / MSYS2, or run the underlying
  `asciidoctor-pdf` / `ruby` commands directly; see the `Makefile` recipes.)

### Building on WSL (canonical build environment)

The reference builds are produced on **WSL Ubuntu** with **Ruby 3.2.3 via rbenv**.
The committed `Gemfile.lock` is pinned to the `x86_64-linux` platform for that
setup, so builds are reproducible there. From a normal interactive WSL shell:

```sh
cd ~/repos/asciidoctor-themekit
bundle install          # installs the locked gem versions into the active rbenv ruby
make build THEME=classic
```

GNU Make 4.3 and rbenv Ruby 3.2.3 are already present; `bundle install` adds the
locked gems. The `make` recipes call `asciidoctor-pdf` / `ruby` directly (not
`bundle exec`); rbenv's shims resolve them to the versions installed above.

> Note: an old `/usr/local/bin/asciidoctor-pdf` binstub (from a long-removed Ruby)
> is harmlessly shadowed by rbenv's shims, which always come first on PATH.

### Optional features

| Feature | Needs |
|---------|-------|
| STEM / math blocks | the `asciidoctor-mathematical` gem (native deps) |
| CJK / emoji / exotic glyphs | a fallback font added to the theme's `font: catalog:` |
| `make kdp` (print proof) | Ghostscript (`gs`) on PATH, for the grayscale-flatten step |

## Usage

```sh
make build THEME=classic      # render test/master.adoc -> out/classic.pdf
make kdp THEME=classic        # print/KDP proof -> out/classic-kdp.pdf (prepress, B&W code)
make package THEME=classic    # zip themes/classic/ -> out/classic.zip (for sale)
make new NAME=mytheme         # scaffold themes/mytheme/ from themes/_template/
make list                     # list available themes
make all                      # build every theme (screen + KDP where present)
make clean                    # remove out/
```

### Print / KDP variants

A theme may ship a print variant named `<theme>-kdp-theme.yml` that `extends` the
screen theme plus the bundled `default-for-print`, forcing pure-black body text on
a white page (Amazon KDP prints tinted/near-black text smudgy and hard to read).

`make kdp THEME=<name>` renders that variant with:

- `-a media=prepress` — double-sided layout with blank pages so chapters start on
  a recto (right-hand) page, plus crop marks when the theme defines a bleed.
- `-a rouge-style=bw` — grayscale source highlighting (overrides the document's
  `:rouge-style:`) so code prints cleanly in a black-and-white interior.

It then pipes the result through **Ghostscript** to flatten it to true grayscale
(`-sColorConversionStrategy=Gray -dProcessColorModel=/DeviceGray`). This is
deliberately done as a post-process rather than theme-by-theme color overrides:
a theme can only ever control its own admonition icons and accents, never a
raster image a book's content embeds — Ghostscript converts everything
uniformly in one pass, so the PDF is a true WYSIWYG B&W proof. Requires `gs` on
PATH; `make build` (the screen/digital PDF) is unaffected.

Custom-font themes are handled automatically: both `build` and `kdp` pass
`-a pdf-fontsdir=themes/<name>/fonts,GEM_FONTS_DIR`, so a theme's bundled fonts
resolve alongside the built-in families.

If `make` isn't available, the equivalent render command is:

```sh
asciidoctor-pdf \
  -a pdf-themesdir=themes/classic -a pdf-theme=classic \
  -r ./themes/classic/extensions.rb \
  -D out -o classic.pdf test/master.adoc
```

## Layout

```
themekit/
├── test/
│   ├── body.adoc            # the shared feature content (one copy)
│   ├── master.adoc          # default header + attributes + include body (most themes)
│   ├── fitzpatrick.adoc     # per-theme variant (e.g. :!chapter-signifier:)
│   └── images/              # cover + sample figures (SVG)
├── themes/
│   ├── _template/           # scaffold to copy for a new theme
│   ├── classic/             # worked example (6x9 serif book theme) + classic-kdp
│   └── fitzpatrick/         # custom theme w/ bundled fonts + fitzpatrick-kdp
├── scripts/                 # package.rb, new_theme.rb (called by the Makefile)
├── Makefile
└── Gemfile
```

## Authoring a theme

A theme is two files in `themes/<name>/`:

- **`<name>-theme.yml`** — the [Asciidoctor PDF theme language](https://docs.asciidoctor.org/pdf-converter/latest/theme/):
  page geometry, fonts, colors, headings, tables, admonitions, running
  headers/footers, and the title page. `extends: default` lets you override only
  what you need.
- **`extensions.rb`** — an *extended converter* for layout that YAML can't
  express: custom title pages (`ink_title_page`), chapter openers
  (`ink_chapter_title`), decorative page furniture, recto/verso-aware placement.
  Only **one** converter may `register_for 'pdf'` — put every override in a single
  converter class, or the last `register_for` silently wins.
- **`<name>-kdp-theme.yml`** *(optional)* — a print variant for `make kdp`
  (see [Print / KDP variants](#print--kdp-variants)).

Start from `themes/_template/`, both files are documented skeletons. Run
`make build THEME=<name>` frequently and inspect the PDF as you go.

### Per-theme test documents

Every test doc `include::`s the **same shared content** (`test/body.adoc`), so a
fix to the test book applies to all themes — no content duplication. Each doc
carries its **own full header** (title + attributes), which is deliberate: the
header doubles as a copy-paste starting point for a reader's own `book.adoc`, so
it needs to be complete and self-contained, not assembled from shared partials.

When a theme needs different *document* settings (not styling), add
`test/<theme>.adoc`. The Makefile uses it automatically for
`make build`/`make kdp THEME=<theme>`, falling back to `test/master.adoc`.

Example — `test/fitzpatrick.adoc` disables the chapter signifier so chapter
titles are just the number ("1"), matching how the Fitzpatrick theme is
published. Theme-specific attributes go at the **bottom** of the header so
they stand out from the common set:

```asciidoc
= The Asciidoctor Themekit Test Book
Martin Fitzpatrick <martin@mfitzp.com>
v1.0, 2026-11-02
:doctype: book
:source-highlighter: rouge
:rouge-style: github
// ... the rest of the common attributes ...

// Theme-specific overrides:
:!chapter-signifier:

include::body.adoc[]
```

Use this for any doc-level attribute that should vary by theme — `rouge-style`,
`chapter-signifier`, `toclevels`, etc. **Page/trim size** is already theme-owned
(set `page.size` in the theme YAML), so it does not belong here.

> **Colors are quoted bare-hex strings** (`'1b2a4a'`), never `#`-prefixed: an
> unquoted `#1b2a4a` is a YAML comment (the value becomes null) and an all-digit
> value like `000000` parses as the integer 0. Quote them.

## KDP margin calculator

Amazon KDP rejects a paperback if its inside (gutter) margin is below a
minimum that scales with final page count — but changing the margin reflows
the text, which changes the page count, which can shift which bracket you're
in. `scripts/kdp_margins.rb` looks up KDP's current minimums locally so you
can iterate without a render → upload → reject → re-render round trip:

```sh
ruby scripts/kdp_margins.rb --pages 240
ruby scripts/kdp_margins.rb --pages 240 --trim 6x9 --paper cream --bleed
ruby scripts/kdp_margins.rb --pages 240 --buffer 0.0625   # add a safety margin
ruby scripts/kdp_margins.rb --pages 240 --json            # machine-readable
```

It prints the minimum inside/outside margins, a ready-to-paste `page:` block
for a `<theme>-kdp-theme.yml`, and (as a bonus, since paper type affects this
instead of the margin) the spine width and full cover size. The gutter
margin itself depends only on page count, not paper weight — paper type only
changes the spine width and the max page count KDP allows for a trim size.
Run `ruby scripts/kdp_margins.rb --help` for all options.

## Packaging for distribution

`make package THEME=<name>` produces `out/<name>.zip` containing the theme folder,
ready to sell or share. Font licensing is your responsibility — only bundle fonts
you have the right to redistribute.
