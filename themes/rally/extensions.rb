# frozen_string_literal: true

# Rally extended converter for Asciidoctor PDF
# =============================================================================
# The O'Reilly "animal book" opener, reproduced: a small uppercase "CHAPTER N"
# kicker, right-aligned, above a full-width rule; then a large bold sans title,
# also right-aligned, beneath it. The title page mirrors it (rule + right-aligned
# sans title + italic serif subtitle). Applied to:
#   * chapter openers    (ink_chapter_title)
#   * part dividers      (ink_part_title, aliased)
#   * the title page     (ink_title_page)
# Loaded via:  asciidoctor-pdf -r ./themes/rally/extensions.rb ...
#
# Only ONE converter may register_for 'pdf' — keep all overrides in this class.
# Hook signatures verified against asciidoctor-pdf 2.3.27.
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    ACCENT = "2c6e9b" # steel blue — keep in sync with $brand-accent

    # Split "Chapter 1. Title" / "Part One: Title" / "Appendix A: Title" into a
    # kicker label + the title proper. Front-matter (e.g. "Colophon") has no
    # separator, so it becomes the title with no kicker.
    def ink_chapter_title(node, title, opts = {})
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      number, name = title.split(". ", 2)
      number, name = title.split(": ", 2) if name.nil?
      number, name = nil, title if name.nil?

      move_down 18
      theme_font :heading do
        if number
          ink_heading number, { size: 10.5, align: :right, color: ACCENT,
                                 text_transform: "uppercase", margin_top: 0, margin_bottom: 5 }
        end
        stroke_horizontal_rule ACCENT, line_width: 0.75
        move_down 10
        ink_heading name, { size: 24, align: :right, line_height: 1.0, margin_top: 0, margin_bottom: 0 }
      end
      move_down 34
    end
    alias ink_part_title ink_chapter_title

    # Title page: edition-style layout — rule, right-aligned bold sans title,
    # italic serif subtitle, authors lower down.
    def ink_title_page(doc)
      title = doc.doctitle partition: true
      move_down 150
      stroke_horizontal_rule ACCENT, line_width: 0.75
      move_down 8
      theme_font :title_page_title do
        ink_prose title.main, align: :right, line_height: 1.0, margin: 0
      end
      if title.subtitle
        move_down 8
        theme_font :title_page_subtitle do
          ink_prose title.subtitle, align: :right, line_height: 1.1, margin: 0
        end
      end
      if doc.attr? "authors"
        move_down 48
        theme_font :title_page_authors do
          ink_prose (doc.attr "authors"), align: :right, margin: 0
        end
      end
    end

    # Short centered accent rule for thematic breaks.
    def convert_thematic_break(node)
      move_down 8
      rule_width = 48
      left = bounds.left + ((bounds.width - rule_width) / 2.0)
      stroke do
        self.line_width = 1
        stroke_color ACCENT
        horizontal_line left, left + rule_width, at: cursor
      end
      move_down 8
    end
  end
end
