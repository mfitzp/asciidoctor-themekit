# Asciidoctor Themekit

This folder contains a selection of themes for Asciidoctor PDF, along with
test documents to validate that the themes work in all ways required for the
publishing of paperback books, and digital PDFs. The 8 themes are sold
commercially (individually and as a combined bundle) — see "Packaging &
selling" below.

## Environment & toolchain

- Repo is **hosted on WSL Ubuntu** at `/home/martin/repos/asciidoctor-themekit`.
  From Windows, `U:\` maps to the WSL root, so `U:\home\martin\...` ==
  `/home/martin/...`.
- WSL Ubuntu is the **canonical build environment**: Ruby via **rbenv 3.2.3**
  (shims at `~/.rbenv/shims`), GNU Make 4.3. Gems from `bundle install`:
  asciidoctor-pdf 2.3.27, rouge 5.1.0, rubyzip 3.7.0, text-hyphen 1.6.0,
  concurrent-ruby 1.3.8. `Gemfile.lock` is committed, pinned to `x86_64-linux`.
- Output goes to `out/` (gitignored).
- Running commands from PowerShell via `wsl -d Ubuntu -- bash -c "..."`
  mangles `$HOME`/`$PATH`/`$(...)`; use `bash -ic` (interactive, so rbenv
  shims load) instead of `-lc`/`-c`. Shell `for` loops with `$t`-style
  variables get mangled across the PowerShell→WSL boundary — run each
  iteration as its own separate command instead of looping in one invocation.
- Windows side also works for quick checks: Ruby 3.3 at `C:\Ruby33-x64` (not
  on PATH). `make` isn't installed on Windows — run the `asciidoctor-pdf`
  recipe directly if needed there.
- Built-in default theme only bundles `Noto Serif` + `M+ 1mn` (mono). CJK/
  emoji/exotic glyphs and STEM math (`asciidoctor-mathematical`) are
  documented limitations, not bugs to fix.

## Build tooling preference

Martin prefers **Makefiles over Rake** (more familiar), despite Ruby being
the core dependency. Keep `make build/kdp/package/bundle/new/list/all/clean`
as the entry points; delegate non-render tasks (zip, scaffold) to small Ruby
helper scripts in `scripts/` so recipes stay single-command.

Root `Makefile` targets:
- `make build THEME=x` — screen PDF, `-a pdf-folio-placement=physical`.
- `make kdp THEME=x` — prepress/KDP variant (`<x>-kdp-theme.yml`), rendered
  then Ghostscript-flattened to true grayscale (`out/<x>-kdp.pdf`).
- `make package THEME=x` — depends on `build kdp`, zips via
  `scripts/package.rb` → `out/<x>.zip`.
- `make bundle` — depends on `all` (builds every theme fresh), zips via
  `scripts/package_bundle.rb` → `out/asciidoctor-themekit-bundle.zip`.
- `make new NAME=x` — scaffolds `themes/x/` from `themes/_template/`.
- `make list` / `make all` / `make clean`.

## Theme-authoring gotchas

- **Colors must be quoted bare-hex strings** (`'1b2a4a'`). Unquoted `#1b2a4a`
  is a YAML comment (value → null); all-digit `000000` unquoted parses as
  integer 0. Both fail silently.
- **Only one converter may `register_for 'pdf'`** per `extensions.rb` — a
  second call silently replaces the first. Keep all overrides in one class.
- **Custom fonts need `-a pdf-fontsdir`**; Makefile passes
  `themes/<t>/fonts,GEM_FONTS_DIR`. Prawn only loads **TTF**, not OTF.
- **Every theme ships a `-kdp` variant**: `themes/<t>/<t>-kdp-theme.yml`
  extends `[<t>, default-for-print]`, sets `base.font-color: '000000'` + white
  page. `_template` includes this scaffold; `new_theme.rb` renames it.
- `admonition_background_color` is honored by stock asciidoctor-pdf; per-type
  tints need a converter that promotes `admonition_<type>_*` onto
  `admonition_*` per block.
- **Per-theme test docs**: each `test/<theme>.adoc` is fully self-contained
  (own header + attributes inlined, no shared `_attributes.adoc` on purpose —
  must stay copy-paste-ready for a reader's own book). All include
  `test/body.adoc` for shared content. Makefile picks
  `test/<theme>.adoc` if present, else `test/master.adoc`. Page/trim size is
  theme-owned (`page.size` in YAML), not a doc attribute.
- **KDP grayscale fix**: KDP admonition icons and hardcoded Ruby accent
  colors (e.g. literal hex in `extensions.rb`) don't desaturate via theme
  overrides, and a theme-level fix can't reach raster images a book embeds
  either. Fixed once, centrally: `make kdp` pipes its output through
  Ghostscript (`gs -sDEVICE=pdfwrite -sColorConversionStrategy=Gray
  -dProcessColorModel=/DeviceGray`) as a final flatten pass. Requires `gs` on
  PATH.
- **`pdf-folio-placement`**: defaults to `'virtual'` numbering for screen
  builds vs `'physical'` when `media=prepress` (KDP). An unnumbered
  front-matter page can shift virtual-vs-physical parity by one, putting a
  running header on the wrong side even though the printed folio looks
  right. Fixed globally via `-a pdf-folio-placement=physical` on the `build`
  target too.
- **Chapter/part openers must suppress the running header** on their own
  page: `@disable_running_content[:header] << page_number if
  @disable_running_content` at the top of `ink_chapter_title`/
  `ink_part_title` (or a shared opener helper). Don't trust a sub-agent/past
  claim that a theme "already has this" without a direct render check.
- If a theme's font is missing a glyph used by a macro's default content
  string (e.g. ET Book lacking U+203A for `menu_caret_content`), override the
  content string itself (`menu.caret-content: ' > '`) rather than relying on
  fallback-font substitution.
- Google Fonts has migrated many families to **variable-only** TTFs, which
  Prawn can't use — must source static TTFs. Reliable static sources: OFL
  static files on google/fonts raw (PT Serif, Spectral, Barlow Condensed,
  Space Mono, IBM Plex Mono, Lato, Patrick Hand, Gentium Book Plus); GitHub
  releases for Inter, JetBrains Mono, Source Serif 4/Sans 3; ET Book from
  edwardtufte/et-book master.

## The 8 themes

Each has `<name>-theme.yml` (screen) + `<name>-kdp-theme.yml` (print) +
`extensions.rb` + `README.md` + `example-book.adoc` + bundled fonts under
`fonts/` (with license text in `fonts/LICENSES/`) except classic, which uses
only Asciidoctor PDF's built-in fonts.

- **classic** — 6x9 serif book, built-in fonts only. Original/reference theme.
- **fitzpatrick** — Martin's own; Crimson Pro + Montserrat + Source Code Pro.
  Ships with `:!chapter-signifier:` (bare-number chapter titles).
- **pragma** — Pragmatic Bookshelf feel; Source Serif 4 + Inter + JetBrains
  Mono; brick-red; large roman serif (Cardo) + full-measure grey rule.
- **rally** — O'Reilly feel; PT Serif + Source Sans 3 + IBM Plex Mono;
  steel-blue; "CHAPTER N" kicker over a rule.
- **steam** — No Starch/industrial; Spectral + Barlow Condensed + Space Mono;
  burnt-orange; giant centred chapter numeral, uppercase condensed titles.
- **empire** — Penguin/Tschichold; Gentium Book Plus; Penguin-orange,
  centered folios, hairline rules, outline-only blocks. No native drop caps.
- **dive** — Head First/playful; Lato + Permanent Marker + Luckiest Guy +
  Patrick Hand + Space Mono (Permanent Marker/Luckiest Guy are Apache 2.0,
  under `apache/` not `ofl/` in google/fonts); teal, rounded tinted boxes.
- **tufty** — Tufte; ET Book; cream page (screen only), wide outer margin,
  ragged-right, booktabs tables. Sidenotes are not native — rendered as
  footnotes instead.

Theme READMEs intentionally do **not** include an "Inspiration →
interpretation" table — top-of-file descriptions are evocative enough on
their own. Genuine limitations (e.g. no native drop caps, sidenotes as
footnotes, per-book cover art) live under their own `## Limitations` header
instead.

## Packaging & selling

Two sellable products, same underlying machinery:

- **Individual theme**: `make package THEME=<name>` → `out/<name>.zip`.
  Always depends on `build kdp` so the bundled preview PDFs are fresh.
- **Bundle**: `make bundle` → `out/asciidoctor-themekit-bundle.zip`. Depends
  on `all`. Same per-theme contents, nested under each theme's name, plus
  `themes/README.md` + `themes/Makefile` at the bundle root.

Shared zip logic lives in `scripts/lib/theme_packager.rb` (`ThemePackager`),
used by both `scripts/package.rb` and `scripts/package_bundle.rb` so the two
paths can't drift. It explicitly skips any `*.pdf` inside a theme folder
during the glob (the two real previews — `preview.pdf`/`preview-kdp.pdf` —
are added explicitly from `out/`), guarding against stray build artifacts
(e.g. manual-test PDFs, or once an accidentally-saved `.afdesign` source
file) silently shipping to customers.

**Buyer-facing Makefile** (`themes/_template/Makefile`, copied verbatim into
every theme folder): self-detects its theme name via
`$(notdir $(CURDIR))`, zero per-theme editing needed. Targets: `build`,
`kdp` (color — already fine without an extra grayscale pass), `kdp-gray`
(optional, needs Ghostscript), `clean`. This is deliberately simpler than the
internal dev Makefile — no `THEME=` var, no repo-root dependency. Buyer
README.md files only ever reference commands this Makefile actually
supports (no `make package`, no `THEME=`, etc. — those are dev-only).

`themes/Makefile` (bundle-root convenience) loops `make -C <theme> <target>`
over every theme subdir.

Theme discovery in Makefiles must use `$(wildcard themes/*/)` (trailing
slash = directories only) — `$(wildcard themes/*)` previously picked up
`themes/README.md` as a fake theme name and broke `make all`.

