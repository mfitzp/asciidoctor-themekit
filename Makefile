# Asciidoctor Themekit
#
# Common tasks:
#   make build THEME=classic      Render test/master.adoc with a theme -> out/
#   make kdp THEME=classic        Render the print/KDP variant (<theme>-kdp) in
#                                 prepress mode -> out/<theme>-kdp.pdf
#   make package THEME=classic    Zip themes/classic/ -> out/classic.zip (for sale)
#   make new NAME=mytheme         Scaffold themes/mytheme/ from themes/_template/
#   make list                     List available themes
#   make all                      Build every theme (screen + KDP where present)
#   make bundle                   Build every theme + zip them all into one
#                                 combined archive -> out/asciidoctor-themekit-bundle.zip
#   make clean                    Remove the out/ directory
#
# Requirements: ruby + asciidoctor-pdf on PATH (run `bundle install` first),
# plus Ghostscript (`gs`) for the `kdp` target's grayscale-flatten step.

THEME       ?= classic
THEMES_DIR  := themes
TEST_DOC    := test/master.adoc
OUT_DIR     := out

# Per-theme test document: test/<theme>.adoc if it exists (so a theme can set its
# own doc attributes — chapter-signifier, rouge-style, etc.), else the default.
# Both variants share test/body.adoc + test/_attributes.adoc, so there's no
# content duplication.
DOC          = $(or $(wildcard test/$(THEME).adoc),$(TEST_DOC))

# Font search path for a build: the theme's own fonts/ dir first, then the
# bundled gem fonts (GEM_FONTS_DIR) so built-in families + fallbacks still
# resolve. Quoted when used so the shell keeps it as a single argument.
FONTSDIR    = $(THEMES_DIR)/$(THEME)/fonts,GEM_FONTS_DIR

# Discover theme folders (any themes/<name>/ except the _template scaffold).
# The trailing slash in the wildcard pattern matters: it matches directories
# only, so top-level files directly under themes/ (e.g. themes/README.md)
# aren't mistaken for a theme name.
THEMES := $(filter-out _template,$(notdir $(patsubst %/,%,$(wildcard $(THEMES_DIR)/*/))))

.PHONY: build kdp package new list all bundle clean help

help:
	@echo "Targets: build | kdp | package | new | list | all | bundle | clean"
	@echo "  make build THEME=classic"
	@echo "  make kdp THEME=classic        # prepress print variant (<theme>-kdp)"
	@echo "  make package THEME=classic    # sellable zip for one theme"
	@echo "  make bundle                   # sellable zip for every theme"
	@echo "  make new NAME=mytheme"

# Screen / digital PDF: the base <theme>.
#   pdf-folio-placement=physical -> recto/verso (and therefore which side a
#     running header lands on) is based on actual physical page position, not
#     the "virtual" (numbering-aware) page count. Without this, an unnumbered
#     front-matter page (e.g. the cover) can shift virtual vs physical parity
#     by one, putting a front-matter running header on the wrong side even
#     though its own printed folio looks right. `make kdp` already gets this
#     for free because `media=prepress` defaults to 'physical'; screen builds
#     don't, so it's set explicitly here to match.
build: $(OUT_DIR)
	asciidoctor-pdf \
	  -a pdf-themesdir=$(THEMES_DIR)/$(THEME) \
	  -a pdf-theme=$(THEME) \
	  -a "pdf-fontsdir=$(FONTSDIR)" \
	  -a pdf-folio-placement=physical \
	  -r ./$(THEMES_DIR)/$(THEME)/extensions.rb \
	  -D $(OUT_DIR) \
	  -o $(THEME).pdf \
	  $(DOC)
	@echo "Rendered $(OUT_DIR)/$(THEME).pdf"

# Paperback / KDP proof: the <theme>-kdp variant in prepress mode, then
# grayscale-flattened with Ghostscript so the PDF is a true WYSIWYG B&W proof —
# this covers admonition icons, any hardcoded accent colors in a theme's
# extensions.rb, and any images a book's content embeds, uniformly, in one pass
# (a theme-level color fix could only ever reach admonition icons).
#   media=prepress   -> double-sided layout, blank pages so chapters start recto,
#                       and crop marks when the theme defines a bleed.
#   rouge-style=bw   -> grayscale source highlighting (CLI overrides the doc's
#                       :rouge-style:) so code prints cleanly in a B&W interior.
# Requires Ghostscript (`gs`) on PATH.
kdp: $(OUT_DIR)
	asciidoctor-pdf \
	  -a pdf-themesdir=$(THEMES_DIR)/$(THEME) \
	  -a pdf-theme=$(THEME)-kdp \
	  -a "pdf-fontsdir=$(FONTSDIR)" \
	  -a media=prepress \
	  -a rouge-style=bw \
	  -r ./$(THEMES_DIR)/$(THEME)/extensions.rb \
	  -D $(OUT_DIR) \
	  -o $(THEME)-kdp-color.pdf \
	  $(DOC)
	gs -q -sOutputFile=$(OUT_DIR)/$(THEME)-kdp.pdf -sDEVICE=pdfwrite \
	  -sColorConversionStrategy=Gray -dProcessColorModel=/DeviceGray \
	  -dCompatibilityLevel=1.4 -dNOPAUSE -dBATCH \
	  $(OUT_DIR)/$(THEME)-kdp-color.pdf
	rm -f $(OUT_DIR)/$(THEME)-kdp-color.pdf
	@echo "Rendered $(OUT_DIR)/$(THEME)-kdp.pdf (prepress/KDP, grayscale-flattened)"

# Zip themes/<name>/ for sale, including a freshly-rendered preview PDF (screen
# + KDP). Depends on build+kdp so `make package` always ships a current preview,
# never a stale one left over from an earlier run.
package: build kdp
	ruby scripts/package.rb $(THEME)

new:
	ruby scripts/new_theme.rb $(NAME)

list:
	@echo "Available themes: $(THEMES)"

# Build every theme's screen PDF, plus its KDP variant when a <theme>-kdp-theme.yml exists.
all:
	@for t in $(THEMES); do \
	  $(MAKE) build THEME=$$t; \
	  [ -f $(THEMES_DIR)/$$t/$$t-kdp-theme.yml ] && $(MAKE) kdp THEME=$$t || true; \
	done

# Build every theme fresh, then zip them all into one combined sellable
# archive (out/asciidoctor-themekit-bundle.zip). Depends on `all` so every
# theme's preview is current, never stale.
bundle: all
	ruby scripts/package_bundle.rb

$(OUT_DIR):
	ruby -e "require 'fileutils'; FileUtils.mkdir_p('$(OUT_DIR)')"

clean:
	ruby -e "require 'fileutils'; FileUtils.rm_rf('$(OUT_DIR)')"
	@echo "Removed $(OUT_DIR)/"
