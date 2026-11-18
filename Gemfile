# frozen_string_literal: true

source "https://rubygems.org"

# Core converter for rendering AsciiDoc to PDF.
gem "asciidoctor-pdf", "~> 2.3"

# Syntax highlighter used by the test document's source listings.
# asciidoctor-pdf works with rouge 3/4/5; allow the latest.
gem "rouge", ">= 4.0"

# Enables hyphenation of justified body text (paperback-quality typesetting).
# Referenced by `base-hyphens` in the theme YAML; harmless if a theme omits it.
gem "text-hyphen", "~> 1.5"

# Used by scripts/package.rb to build distributable theme .zip archives
# (cross-platform, no reliance on a system `zip` binary). The script uses the
# named-parameter API common to rubyzip 2.x and 3.x.
gem "rubyzip", ">= 2.3"

# Optional but commonly needed for theme work:
#   prawn-svg       -> SVG images in PDFs (installed transitively by asciidoctor-pdf)
#   concurrent-ruby -> kept recent; older releases trip a logger deprecation on new Rubies
gem "concurrent-ruby", ">= 1.3.4"
