# frozen_string_literal: true

# Steam extended converter for Asciidoctor PDF
# =============================================================================
# The No Starch Press opener, reproduced: a GIANT centered chapter number in a
# heavy black grotesque, with the chapter title in bold UPPERCASE, letter-spaced
# and centred beneath it. Part dividers get a huge centred "PART N" + uppercase
# subtitle. Applied to:
#   * chapter openers  (ink_chapter_title)
#   * part dividers    (ink_part_title)
# Loaded via:  asciidoctor-pdf -r ./themes/steam/extensions.rb ...
#
# Only ONE converter may register_for 'pdf' — keep all overrides in this class.
# Colours are read from the theme (heading colour) so the KDP/print variant stays
# black-and-white. Hook signatures verified against asciidoctor-pdf 2.3.27.
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    DISPLAY = "Archivo Black"

    # Big centred display element + uppercase letter-spaced title beneath it.
    def steam_opener(big_text, big_size, title_text)
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      ink = @theme.heading_font_color || "1a1a1a"
      move_down 26
      if big_text
        font DISPLAY do
          character_spacing(big_size > 60 ? 0 : 2) do
            ink_prose big_text, align: :center, size: big_size, color: ink, line_height: 1.0, margin: 0
          end
        end
        move_down 14
      end
      font DISPLAY do
        character_spacing 3 do
          ink_prose title_text.upcase, align: :center, size: 17, color: ink, line_height: 1.2, margin: 0
        end
      end
      move_down 32
    end

    # Chapter: giant numeral + uppercase title. Front matter (no number) just gets
    # the uppercase title.
    def ink_chapter_title(node, title, opts = {})
      number, name = title.split(". ", 2)
      if name
        steam_opener (number[/\d+/] || number), 120, name
      else
        steam_opener nil, 0, title
      end
    end

    # Part: giant "PART ONE" + uppercase subtitle.
    def ink_part_title(node, title, opts = {})
      number, name = title.split(": ", 2)
      if name
        steam_opener number.upcase, 44, name
      else
        steam_opener nil, 0, title
      end
    end

    # Title page: heavy uppercase black title, condensed uppercase subtitle,
    # author — centred, No Starch style.
    def ink_title_page(doc)
      title = doc.doctitle partition: true
      ink = @theme.heading_font_color || "1a1a1a"
      move_down 90
      font DISPLAY do
        character_spacing 1 do
          ink_prose title.main.upcase, align: :center, size: 32, color: ink, line_height: 1.05, margin: 0
        end
      end
      if title.subtitle
        move_down 18
        font "Barlow Condensed", style: :bold do
          character_spacing 2 do
            ink_prose title.subtitle.upcase, align: :center, size: 16, color: ink, line_height: 1.1, margin: 0
          end
        end
      end
      if doc.attr? "authors"
        move_down 44
        font "Barlow Condensed", style: :bold do
          ink_prose (doc.attr "authors"), align: :center, size: 15, color: ink, margin: 0
        end
      end
    end

    # Thematic breaks: a short, heavy centred accent rule.
    def convert_thematic_break(node)
      move_down 9
      rule_width = 54
      left = bounds.left + ((bounds.width - rule_width) / 2.0)
      stroke do
        self.line_width = 2
        stroke_color "d4571f"
        horizontal_line left, left + rule_width, at: cursor
      end
      move_down 9
    end
  end
end
