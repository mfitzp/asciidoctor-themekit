# frozen_string_literal: true

# Dive extended converter for Asciidoctor PDF
# =============================================================================
# The Head First opener: a GIANT chapter number on the left (chunky display
# face), with the chapter title in bold-italic sans stacked to its right.
# Front matter / parts (no number) just get the bold-italic title.
# Loaded via:  asciidoctor-pdf -r ./themes/dive/extensions.rb ...
# (wired up by `make build THEME=dive` / `make kdp`).
#
# Only ONE converter may register_for 'pdf' — keep all overrides in this class.
# Hook signatures verified against asciidoctor-pdf 2.3.27.
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    ACCENT  = "14938c" # teal — keep in sync with $brand-accent
    INK     = "232323"
    NUMERAL = "Luckiest Guy" # chunky display face for the big number
    TITLE   = "Lato"         # bold-italic sans title

    # Chapter opener: giant numeral left, bold-italic title to its right.
    def ink_chapter_title(node, title, opts = {})
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      number, name = title.split(". ", 2)
      number, name = title.split(": ", 2) if name.nil?
      move_down 16

      if name && number =~ /\d/
        num = number[/\d+/]
        num_box_h = 60
        start_top = cursor
        float do
          bounding_box [bounds.left, start_top], width: 78, height: num_box_h do
            font NUMERAL do
              ink_prose num, align: :left, size: 54, color: ACCENT, line_height: 1.0, margin: 0
            end
          end
        end
        indent 88 do
          move_down 9
          font TITLE, style: :bold_italic do
            ink_prose name, align: :left, size: 22, color: INK, line_height: 1.05, margin: 0
          end
        end
        # drop below the taller of (number box, title) before the body
        move_cursor_to(start_top - num_box_h) if cursor > start_top - num_box_h
      else
        font TITLE, style: :bold_italic do
          ink_prose title, align: :left, size: 22, color: INK, line_height: 1.05, margin: 0
        end
      end
      move_down 26
    end

    # Part divider: a loud, centred, chunky "PART ONE" over the title (Head First
    # doesn't use parts, so this is Dive's own playful take).
    def ink_part_title(node, title, opts = {})
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      number, name = title.split(": ", 2)
      name ||= title
      move_down 110
      if number
        font NUMERAL do
          ink_prose number.upcase, align: :center, size: 42, color: ACCENT, line_height: 1.0, margin: 0
        end
        move_down 6
        rule_w = 60
        left = bounds.left + ((bounds.width - rule_w) / 2.0)
        stroke do
          self.line_width = 3
          stroke_color ACCENT
          horizontal_line left, left + rule_w, at: cursor
        end
        move_down 18
      end
      font TITLE, style: :bold_italic do
        ink_prose name, align: :center, size: 26, color: INK, line_height: 1.05, margin: 0
      end
      move_down 24
    end

    # Short centered teal rule for thematic breaks.
    def convert_thematic_break(node)
      move_down 8
      rule_width = 50
      left = bounds.left + ((bounds.width - rule_width) / 2.0)
      stroke do
        self.line_width = 1.5
        stroke_color ACCENT
        horizontal_line left, left + rule_width, at: cursor
      end
      move_down 8
    end
  end
end
