# frozen_string_literal: true

# Classic extended converter for Asciidoctor PDF
# =============================================================================
# Page-positioning logic that the YAML theme cannot express. Loaded via:
#   asciidoctor-pdf -r ./themes/classic/extensions.rb ...
# (wired up automatically by `make build THEME=classic`).
#
# Hook signatures verified against asciidoctor-pdf 2.3.27:
#   convert_thematic_break(node)
#   ink_chapter_title(node, title, opts = {})
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    ACCENT = "9a7d2e" # keep in sync with $brand-accent in classic-theme.yml

    # Render thematic breaks ('''), as a short, centered gold ornament — the
    # classic "scene break" used between passages in a book.
    def convert_thematic_break(node)
      move_down 10
      rule_width = 60
      left = bounds.left + ((bounds.width - rule_width) / 2.0)
      stroke do
        self.line_width = 0.75
        stroke_color ACCENT
        horizontal_line left, left + rule_width, at: cursor
      end
      move_down 10
    end

    # Draw a thin gold rule beneath each chapter title for a crisp chapter
    # opener. `super` lays out the title normally; we add the rule after.
    def ink_chapter_title(node, title, opts = {})
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      super
      move_up 4
      stroke_horizontal_rule ACCENT, line_width: 0.75
      move_down 10
    end
  end
end
