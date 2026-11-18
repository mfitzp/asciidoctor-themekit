# frozen_string_literal: true

# Empire extended converter for Asciidoctor PDF
# =============================================================================
# The Penguin literary look — calm, centred, understated. Chapter/part openers
# are a small letter-spaced kicker (e.g. "CHAPTER 1") over a centred, regular-
# weight serif title, dropped well down the page with generous whitespace. No
# rules, no bold display, no colour. The title page centres a small-caps author
# over a serif title with an italic subtitle, Penguin-style. Applied to:
#   * chapter openers  (ink_chapter_title)
#   * part dividers    (ink_part_title)
#   * the title page   (ink_title_page)
# Loaded via:  asciidoctor-pdf -r ./themes/empire/extensions.rb ...
#
# Only ONE converter may register_for 'pdf' — keep all overrides in this class.
# Hook signatures verified against asciidoctor-pdf 2.3.27.
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    FACE  = "Gentium Book Plus"
    MUTED = "777777" # letter-spaced small caps / subtitles

    # Small letter-spaced kicker over a centred, regular-weight serif title,
    # dropped down the page. `kicker` may be nil (front matter).
    def empire_opener(kicker, name)
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      ink = @theme.heading_font_color || "1a1a1a"
      move_down 96
      if kicker
        font FACE do
          character_spacing 2.5 do
            ink_prose kicker.upcase, align: :center, size: 11, color: MUTED, line_height: 1.0, margin: 0
          end
        end
        move_down 16
      end
      font FACE do
        ink_prose name, align: :center, size: 23, color: ink, line_height: 1.12, margin: 0
      end
      move_down 30
    end

    def ink_chapter_title(node, title, opts = {})
      number, name = title.split(". ", 2)
      name ? (empire_opener number, name) : (empire_opener nil, title)
    end

    def ink_part_title(node, title, opts = {})
      number, name = title.split(": ", 2)
      name ? (empire_opener number, name) : (empire_opener nil, title)
    end

    # Penguin title page: small-caps author, centred serif title, italic subtitle.
    def ink_title_page(doc)
      title = doc.doctitle partition: true
      ink = @theme.heading_font_color || "1a1a1a"
      move_down 110
      if doc.attr? "authors"
        font FACE do
          character_spacing 3 do
            ink_prose (doc.attr "authors").upcase, align: :center, size: 14, color: MUTED, margin: 0
          end
        end
        move_down 34
      end
      font FACE do
        ink_prose title.main, align: :center, size: 30, color: ink, line_height: 1.12, margin: 0
      end
      if title.subtitle
        move_down 22
        font FACE, style: :italic do
          ink_prose title.subtitle, align: :center, size: 15, color: MUTED, margin: 0
        end
      end
    end

    # Thematic break: a short, quiet centred rule.
    def convert_thematic_break(node)
      move_down 10
      rule_width = 40
      left = bounds.left + ((bounds.width - rule_width) / 2.0)
      stroke do
        self.line_width = 0.5
        stroke_color MUTED
        horizontal_line left, left + rule_width, at: cursor
      end
      move_down 10
    end
  end
end
