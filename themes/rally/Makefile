# Build this theme with GNU Make.
#
# This Makefile is self-contained — it works from right here, in this theme's
# own folder, and needs no other part of the Asciidoctor Themekit. It figures
# out the theme's name from this folder's name, so if you copy it elsewhere,
# just keep it alongside the theme's .yml/extensions.rb/fonts files.
#
# Requires: Ruby + asciidoctor-pdf on your PATH (gem install asciidoctor-pdf).
# The optional `kdp-gray` target also needs Ghostscript (`gs`) — see below.
#
# Usage:
#   make build              Render BOOK (default: example-book.adoc) -> screen PDF
#   make build BOOK=mybook.adoc
#   make kdp                Render the print/KDP variant (color) -> <book>-kdp.pdf
#   make kdp-gray           Same, then flatten to true grayscale (needs Ghostscript)
#   make clean              Remove generated PDFs for the current BOOK
#
# BOOK defaults to example-book.adoc, the starter file in this folder — rename
# your own manuscript to that, or pass BOOK=yourfile.adoc on the command line.

NAME := $(notdir $(CURDIR))
BOOK ?= example-book.adoc
BASE  = $(basename $(BOOK))

.PHONY: build kdp kdp-gray clean help

help:
	@echo "Targets: build | kdp | kdp-gray | clean"
	@echo "  make build                 # -> $(BASE).pdf"
	@echo "  make kdp                   # -> $(BASE)-kdp.pdf (color; KDP converts to B&W)"
	@echo "  make kdp-gray              # -> $(BASE)-kdp-gray.pdf (needs Ghostscript)"
	@echo "  make build BOOK=mybook.adoc"

# Screen / digital PDF.
build:
	asciidoctor-pdf \
	  -a pdf-theme=$(NAME) \
	  -a pdf-themesdir=. \
	  -a pdf-fontsdir=fonts \
	  -r ./extensions.rb \
	  $(BOOK)
	@echo "Rendered $(BASE).pdf"

# Paperback / KDP proof, in prepress mode (double-sided layout, blank pages so
# chapters start on a right-hand page; grayscale code highlighting). This is
# color — Amazon KDP's own print pipeline converts a black-and-white-interior
# upload to grayscale automatically, so this is upload-ready as-is.
kdp:
	asciidoctor-pdf \
	  -a pdf-theme=$(NAME)-kdp \
	  -a pdf-themesdir=. \
	  -a pdf-fontsdir=fonts \
	  -a media=prepress \
	  -a rouge-style=bw \
	  -r ./extensions.rb \
	  -o $(BASE)-kdp.pdf \
	  $(BOOK)
	@echo "Rendered $(BASE)-kdp.pdf (prepress/KDP)"

# Optional: flatten the KDP PDF to true grayscale yourself, so your preview
# exactly matches what KDP prints (covers any images you've added too, not
# just theme styling) instead of relying on KDP's own conversion.
# Requires Ghostscript: https://www.ghostscript.com/
kdp-gray: kdp
	gs -q -sOutputFile=$(BASE)-kdp-gray.pdf -sDEVICE=pdfwrite \
	  -sColorConversionStrategy=Gray -dProcessColorModel=/DeviceGray \
	  -dCompatibilityLevel=1.4 -dNOPAUSE -dBATCH \
	  $(BASE)-kdp.pdf
	@echo "Rendered $(BASE)-kdp-gray.pdf"

clean:
	rm -f $(BASE).pdf $(BASE)-kdp.pdf $(BASE)-kdp-gray.pdf
