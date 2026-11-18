# frozen_string_literal: true

# __THEME_NAME__ extended converter for Asciidoctor PDF
# =============================================================================
# The YAML theme handles styling. This file handles *positioning* and layout
# logic that YAML cannot express: custom title-page composition, chapter
# openers, decorative page furniture, recto/verso-aware placement, etc.
#
# It subclasses the registered PDF converter and re-registers itself for 'pdf',
# so it replaces the stock converter when loaded with:
#
#     asciidoctor-pdf -r ./themes/__THEME_NAME__/extensions.rb ...
#
# (The Makefile's `build` target wires this up automatically.)
#
# Only one extensions.rb is loaded per render, so a fixed class name is safe.
#
# Reference: https://docs.asciidoctor.org/pdf-converter/latest/extend/
# To find overridable methods, see the Asciidoctor PDF API docs.
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    # Live example (safe to delete): render thematic breaks ('''), as a short,
    # centered decorative rule instead of the default. This is the override
    # demonstrated in the official Asciidoctor PDF docs, so it is a reliable
    # starting point for learning the extension API.
    def convert_thematic_break(node)
      move_down 6
      stroke_horizontal_rule "c9a227", line_width: 0.5, line_style: :solid
      move_down 6
    end

    # Other common hook points to override (uncomment and customise):
    #
    #   def ink_title_page(doc)           # compose the whole title page by hand
    #   def ink_chapter_title(node, ...)  # chapter openers
    #   def ink_running_content(...)      # custom headers/footers per page side
    #
    # Confirm exact signatures against the installed gem's source before use:
    #   gem which asciidoctor/pdf/converter
  end
end
