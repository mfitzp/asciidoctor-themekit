# frozen_string_literal: true

# Tufty extended converter for Asciidoctor PDF
# =============================================================================
# The Tufte opener: a quiet top-of-page line — the chapter number at the far
# left, then the title in italic serif running across — left-aligned, with
# generous space before the body. No rules, no centring. The title page is
# left-aligned: italic author, a large regular-serif title, then a small-caps
# edition/subtitle line. Applied to:
#   * chapter openers  (ink_chapter_title)
#   * part dividers    (ink_part_title)
#   * the title page   (ink_title_page)
# Loaded via:  asciidoctor-pdf -r ./themes/tufty/extensions.rb ...
#
# NOTE: Tufte's signature margin notes are NOT reproduced (Asciidoctor PDF has
# no native sidenote mechanism); footnotes render at the foot instead. The wide
# outer margin preserves the airy feel.
#
# Only ONE converter may register_for 'pdf' — keep all overrides in this class.
# Hook signatures verified against asciidoctor-pdf 2.3.27.
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    FACE = "ET Book"
    GAP  = "  " # two em-spaces between number and title

    # Top-of-page opener: "<number>   <italic title>", left-aligned.
    def ink_chapter_title(node, title, opts = {})
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      number, name = title.split(". ", 2)
      number, name = title.split(": ", 2) if name.nil?
      ink = @theme.heading_font_color || "111111"
      move_down 6
      text =
        if name && number =~ /\d/
          %(#{number[/\d+/]}#{GAP}<em>#{name}</em>)
        else
          %(<em>#{title}</em>)
        end
      font FACE do
        ink_prose text, align: :left, size: 16, color: ink, line_height: 1.1, margin: 0
      end
      move_down 30
    end
    alias ink_part_title ink_chapter_title

    # Left-aligned Tufte title page: italic author, big serif title, small-caps
    # edition/subtitle.
    def ink_title_page(doc)
      title = doc.doctitle partition: true
      ink = @theme.heading_font_color || "111111"
      move_down 54
      if doc.attr? "authors"
        font FACE, style: :italic do
          ink_prose (doc.attr "authors"), align: :left, size: 17, color: ink, margin: 0
        end
      end
      move_down 70
      font FACE do
        ink_prose title.main, align: :left, size: 30, color: ink, line_height: 1.15, margin: 0
      end
      if title.subtitle
        move_down 16
        font FACE do
          character_spacing 2 do
            ink_prose title.subtitle.upcase, align: :left, size: 13, color: ink, margin: 0
          end
        end
      end
    end

    # Thematic break: a short, quiet centred hairline.
    def convert_thematic_break(node)
      move_down 10
      rule_width = 36
      left = bounds.left + ((bounds.width - rule_width) / 2.0)
      stroke do
        self.line_width = 0.5
        stroke_color "b8b2a3"
        horizontal_line left, left + rule_width, at: cursor
      end
      move_down 10
    end
  end
end
