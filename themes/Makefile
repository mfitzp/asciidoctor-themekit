# Build every theme at once, from the bundle root.
#
# Each theme in this bundle is fully self-contained (its own Makefile, fonts,
# extensions.rb) — this just loops over all of them and runs their own build.
# You can always `cd <theme> && make build` to work with one theme at a time
# instead; see that theme's own Makefile for the full list of targets.
#
# Requires: Ruby + asciidoctor-pdf on your PATH (gem install asciidoctor-pdf).
# `kdp-gray-all` also needs Ghostscript (`gs`) — see each theme's Makefile.
#
# Usage:
#   make build-all        Render every theme's screen PDF
#   make kdp-all          Render every theme's print/KDP PDF (color)
#   make kdp-gray-all     Same, then grayscale-flatten each (needs Ghostscript)
#   make clean-all        Remove generated PDFs for every theme

# Every subdirectory here is a theme. The trailing slash in the wildcard
# pattern matters: it matches directories only, so this file itself and
# README.md aren't mistaken for theme names.
THEMES := $(patsubst %/,%,$(wildcard */))

.PHONY: build-all kdp-all kdp-gray-all clean-all help

help:
	@echo "Targets: build-all | kdp-all | kdp-gray-all | clean-all"
	@echo "Themes found: $(THEMES)"

build-all:
	@for t in $(THEMES); do $(MAKE) -C $$t build; done

kdp-all:
	@for t in $(THEMES); do $(MAKE) -C $$t kdp; done

kdp-gray-all:
	@for t in $(THEMES); do $(MAKE) -C $$t kdp-gray; done

clean-all:
	@for t in $(THEMES); do $(MAKE) -C $$t clean; done
