# frozen_string_literal: true

# Fitzpatrick extended converter for Asciidoctor PDF
# =============================================================================
# Page-positioning / rendering logic the YAML theme cannot express. Loaded via:
#   asciidoctor-pdf -r ./themes/fitzpatrick/extensions.rb ...
# (wired up automatically by `make build THEME=fitzpatrick` and `make kdp`).
#
# IMPORTANT: only ONE converter may be registered for 'pdf' — a second
# `register_for 'pdf'` silently replaces the first. All customisations below
# therefore live in a SINGLE converter class:
#
#   1. convert_admonition   -> per-type admonition background tints
#   2. ink_chapter_title    -> large right-aligned chapter-number openers
#   3. ink_part_title       -> matching part-divider openers (word, not numeral,
#                              auto-sized so it never overflows)
#
# Hook signatures verified against asciidoctor-pdf 2.3.27.
# =============================================================================

require "asciidoctor-pdf"

module ThemekitTheme
  class ExtendedConverter < (Asciidoctor::Converter.for "pdf")
    register_for "pdf"

    # Per-type admonition styling. Stock Asciidoctor PDF reads a single
    # `admonition_*` style; this promotes any `admonition_<type>_*` keys (e.g.
    # admonition_tip_background_color) onto the base `admonition_*` keys for the
    # duration of this one block, so each admonition type can have its own tint.
    def convert_admonition node
      type = node.attr "name"
      key_prefix = %(admonition_#{type}_)
      entries = theme.each_pair.select { |name, _val| name.to_s.start_with? key_prefix }
      return super if entries.empty?

      save_theme do
        entries.each do |name, val|
          theme[%(admonition_#{name.to_s.delete_prefix key_prefix})] = val
        end
        super
      end
    end

    # Chapter openers: split the numbered title into "<number>" and "<name>",
    # render the number very large and right-aligned in light grey, the name
    # beneath it, then a rule. Appendix titles drop the "Appendix " prefix.
    #
    # Front/back-matter titles (Colophon, Dedication, Glossary, Bibliography...)
    # have no "N. " prefix to split off, so `title.split` returns a single
    # element — without this guard that whole word got rendered at the giant
    # size:100 "number" treatment and word-wrapped into the rule. Those titles
    # fall back to a plain right-aligned heading at normal size instead; numbered
    # chapters are completely unaffected.
    def ink_chapter_title node, title, opts = {}
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      move_down cursor * 0.25

      if title.start_with? "Appendix "
        title = title.delete_prefix "Appendix " # drop the "Appendix " label
        title = title.sub ":", "."
      end

      number, name = title.split ".", 2
      if name
        ink_heading number, (opts.merge size: 100, align: :right, color: "DDDDDD", margin_bottom: 0)
        ink_heading name, (opts.merge align: :right, margin_top: 0)
      else
        ink_heading number, (opts.merge align: :right, margin_top: 0)
      end
      stroke_horizontal_rule "DDDDDD", line_width: 2
      move_down theme.block_margin_bottom
    end

    # Part dividers: same visual language as the chapter opener — a giant light
    # grey word above the part name, right-aligned, then a rule — but using the
    # WORD ("One", "Two", "Fourteen"...) instead of a numeral, since parts are
    # titled "Part <Word>: <Name>". Numerals are narrow at any size; words are
    # not, so the word's size is measured and shrunk to fit the column width
    # instead of a fixed size:100 — this is what keeps it from ever overflowing,
    # however long the word is.
    def ink_part_title node, title, opts = {}
      # No running header on the opener page (it already shows the title).
      @disable_running_content[:header] << page_number if @disable_running_content
      move_down cursor * 0.25

      label, name = title.split ": ", 2
      word = label ? label.delete_prefix("Part ") : title

      if name
        word_size = fitzpatrick_fit_size word, max_size: 90, min_size: 32, max_width: bounds.width
        ink_heading word, (opts.merge size: word_size, align: :right, color: "DDDDDD", margin_bottom: 0)
        ink_heading name, (opts.merge align: :right, margin_top: 0)
      else
        ink_heading title, (opts.merge align: :right, margin_top: 0)
      end
      stroke_horizontal_rule "DDDDDD", line_width: 2
      move_down theme.block_margin_bottom
    end

    # Largest font size (stepping down from max_size to min_size) at which
    # `text` renders no wider than max_width, measured in the current heading
    # font. Falls back to min_size if even that doesn't fit (won't happen for
    # any realistic part-number word on a 6in page).
    def fitzpatrick_fit_size text, max_size:, min_size:, max_width:
      size = max_size
      theme_font :heading do
        size -= 2 while size > min_size && (rendered_width_of_string text, size: size) > max_width
      end
      size
    end
  end
end
