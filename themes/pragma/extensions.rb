# frozen_string_literal: true

# Pragma extended converter for Asciidoctor PDF
# =============================================================================
# The Pragmatic Bookshelf signature — a large roman serif title with a medium
# grey rule running the full measure to the right margin — applied to:
#   * chapter openers      (ink_chapter_title)
#   * part-divider pages   (ink_part_title, aliased to the same)
#   * the table of contents (ink_general_heading, role :toctitle)
#   * the title page        (ink_title_page)
# Loaded via:  asciidoctor-pdf -r ./themes/pragma/extensions.rb ...
#
# Only ONE converter may register_for 'pdf' — keep all overrides in this class.
# Hook signatures verified against asciidoctor-pdf 2.3.27.
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    RULE = "8a8a8a" # medium grey — the full-measure Pragmatic rule

    # Full-width grey rule just beneath the current heading baseline.
    def pragma_underline
      move_up 6
      stroke_horizontal_rule RULE, line_width: 1.5
      move_down 14
    end

    # Chapter opener: air above, large serif title (from the theme), then rule.
    def ink_chapter_title(node, title, opts = {})
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      move_down 40
      super
      pragma_underline
    end
    # Part-divider pages get the same treatment (parent aliases part->chapter to
    # the ORIGINAL method, so we must re-alias to our override here).
    alias ink_part_title ink_chapter_title

    # Table-of-contents title: add the rule under it too.
    def ink_general_heading(node, title, opts = {})
      super
      pragma_underline if opts[:role] == :toctitle
    end

    # Title page: serif title with the same rule beneath it.
    def ink_title_page(doc)
      align = (@theme.title_page_text_align || :center).to_sym
      move_down 120
      theme_font :title_page do
        theme_font :title_page_title do
          ink_prose (doc.doctitle partition: true).main, align: align, margin: 0
        end
        move_down 6
        stroke_horizontal_rule RULE, line_width: 1.5
        move_down 12
        if (subtitle = (doc.doctitle partition: true).subtitle)
          theme_font :title_page_subtitle do
            ink_prose subtitle, align: align, margin: 0
          end
        end
        if doc.attr? 'authors'
          move_down 22
          theme_font :title_page_authors do
            ink_prose (doc.attr 'authors'), align: align, margin: 0
          end
        end
        if doc.attr? 'revdate'
          move_down 10
          rev = (doc.attr? 'revnumber') ? %(Version #{doc.attr 'revnumber'}, #{doc.attr 'revdate'}) : (doc.attr 'revdate')
          theme_font :title_page_revision do
            ink_prose rev, align: align, margin: 0
          end
        end
      end
    end

    # Thematic breaks: a short, quiet grey rule.
    def convert_thematic_break(node)
      move_down 8
      rule_width = 48
      left = bounds.left + ((bounds.width - rule_width) / 2.0)
      stroke do
        self.line_width = 1
        stroke_color RULE
        horizontal_line left, left + rule_width, at: cursor
      end
      move_down 8
    end
  end
end
