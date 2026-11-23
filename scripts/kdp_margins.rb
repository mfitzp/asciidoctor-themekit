# frozen_string_literal: true

# Calculate Amazon KDP's minimum paperback interior margins locally, so you
# don't have to do the render -> upload -> get rejected -> re-render dance.
#
#   ruby scripts/kdp_margins.rb --pages 240
#   ruby scripts/kdp_margins.rb --pages 240 --trim 6x9 --paper cream --bleed
#   ruby scripts/kdp_margins.rb --pages 240 --buffer 0.0625
#
# Numbers are transcribed from KDP's "Set Trim Size, Bleed, and Margins" and
# "Create a Paperback Cover" help pages (as of 2026-11). KDP can change these;
# so treat this script as a quick sanity check, not a guarantee.
#
# IMPORTANT: the inside (gutter) margin is driven ONLY by final page count —
# not paper weight/thickness. Paper type (white/cream/color) instead changes:
#   (a) the spine width (for cover sizing), and
#   (b) the max page count KDP allows for a given trim size.
# Because margin size changes text reflow -> changes page count -> can shift
# which bracket you're in, re-run this with the NEW page count after any
# margin or trim change, and iterate until the page count stabilizes.
#
# Yes, I know, this is awful. But it's better than the alternative.

require "optparse"

# --- KDP minimum inside (gutter) margin by final page count ------------------
# Same brackets apply to every trim size.
GUTTER_BRACKETS = [
  [24..150, 0.375],
  [151..300, 0.5],
  [301..500, 0.625],
  [501..700, 0.75],
  [701..828, 0.875],
].freeze

# --- KDP minimum outside / top / bottom margin --------------------------------
# Flat minimum, independent of page count and trim size; only bleed changes it.
OUTSIDE_MARGIN = { no_bleed: 0.25, bleed: 0.375 }.freeze

# Bleed added per edge on an interior page that uses bleed, and (always) on a cover.
BLEED_PER_EDGE = 0.125

# --- Spine width per page, by paper/ink type (inches) -------------------------
SPINE_PER_PAGE = {
  "white" => 0.002252,
  "cream" => 0.0025,
  "color-standard" => 0.002252,
  "color-premium" => 0.002347,
}.freeze

MIN_PAGES_FOR_SPINE_TEXT = 79

# --- Allowed page-count range by trim-size group + paper type -----------------
# "regular" covers 5x8 through 6x9 and similar small/medium trims -- everything
# this repo's themes use. Other groups are included for completeness.
PAGE_COUNT_RANGES = {
  "regular" => { "white" => 24..828, "cream" => 24..776, "color-standard" => 72..600, "color-premium" => 24..828 },
  "8.25x6_or_8.25x8.25" => { "white" => 24..800, "cream" => 24..750, "color-standard" => 72..600, "color-premium" => 24..800 },
  "8.5x8.5_or_8.5x11" => { "white" => 24..590, "cream" => 24..550, "color-standard" => 72..600, "color-premium" => 24..590 },
}.freeze

TRIM_GROUP = {
  "5x8" => "regular", "5.06x7.81" => "regular", "5.25x8" => "regular",
  "5.5x8.5" => "regular", "6x9" => "regular",
  "8.25x6" => "8.25x6_or_8.25x8.25", "8.25x8.25" => "8.25x6_or_8.25x8.25",
  "8.5x8.5" => "8.5x8.5_or_8.5x11", "8.5x11" => "8.5x8.5_or_8.5x11",
}.freeze

def gutter_margin_for(pages)
  bracket = GUTTER_BRACKETS.find { |range, _| range.cover?(pages) }
  bracket && bracket.last
end

def parse_trim(str)
  w, h = str.downcase.delete("in").split("x").map(&:to_f)
  abort "invalid --trim #{str.inspect}, expected e.g. 6x9" unless w&.positive? && h&.positive?
  [w, h]
end

options = {
  trim: "6x9",
  paper: "white",
  bleed: false,
  buffer: 0.0,
  json: false,
}

OptionParser.new do |opts|
  opts.banner = "Usage: ruby scripts/kdp_margins.rb --pages N [options]"
  opts.on("-p", "--pages N", Integer, "Final interior page count (required)") { |v| options[:pages] = v }
  opts.on("-t", "--trim WxH", "Trim size in inches, e.g. 6x9 (default: 6x9)") { |v| options[:trim] = v }
  opts.on("--paper TYPE", %w[white cream color-standard color-premium],
          "Paper/ink type: white, cream, color-standard, color-premium (default: white)") { |v| options[:paper] = v }
  opts.on("--bleed", "Interior uses bleed (default: no bleed)") { options[:bleed] = true }
  opts.on("--buffer INCHES", Float,
          "Extra safety margin added on top of KDP's minimum, in inches (default: 0)") { |v| options[:buffer] = v }
  opts.on("--json", "Print machine-readable JSON instead of text") { options[:json] = true }
  opts.on("-h", "--help", "Show this help") { puts opts; exit }
end.parse!

abort "missing required --pages N (see --help)" unless options[:pages]
pages = options[:pages]
abort "--pages must be a positive integer" unless pages.positive?

trim_w, trim_h = parse_trim(options[:trim])
trim_key = options[:trim].downcase.delete("in")
group = TRIM_GROUP[trim_key]

gutter = gutter_margin_for(pages)
outside = OUTSIDE_MARGIN[options[:bleed] ? :bleed : :no_bleed]

warnings = []
warnings << "page count #{pages} is outside KDP's absolute 24-828 range; no gutter minimum applies" unless gutter
if group
  range = PAGE_COUNT_RANGES[group][options[:paper]]
  if range.nil?
    warnings << "#{options[:paper]} paper isn't offered for trim #{options[:trim]}"
  elsif !range.cover?(pages)
    warnings << "#{pages} pages is outside the allowed #{range.min}-#{range.max} range " \
                "for #{options[:trim]} / #{options[:paper]} paper"
  end
else
  warnings << "trim #{options[:trim]} isn't in this script's lookup table; " \
              "page-count-range validation skipped (gutter/outside margins above are still page-count-only and apply)"
end

result = {
  pages: pages,
  trim: options[:trim],
  paper: options[:paper],
  bleed: options[:bleed],
  buffer_in: options[:buffer],
  gutter_margin_in: gutter,
  outside_margin_in: outside,
  recommended_margin_inner_in: gutter && (gutter + options[:buffer]).round(4),
  recommended_margin_outer_in: (outside + options[:buffer]).round(4),
  recommended_margin_top_bottom_in: (outside + options[:buffer]).round(4),
  warnings: warnings,
}

if options[:paper] != "color-premium" || SPINE_PER_PAGE.key?(options[:paper])
  per_page = SPINE_PER_PAGE[options[:paper]]
  if per_page
    spine = (pages * per_page).round(4)
    result[:spine_width_in] = spine
    result[:spine_text_allowed] = pages >= MIN_PAGES_FOR_SPINE_TEXT

    cover_bleed = BLEED_PER_EDGE # covers always require bleed, regardless of --bleed (interior-only flag)
    result[:cover_width_in] = (2 * cover_bleed + 2 * trim_w + spine).round(4)
    result[:cover_height_in] = (2 * cover_bleed + trim_h).round(4)
  end
end

if options[:json]
  require "json"
  puts JSON.pretty_generate(result)
else
  puts "KDP margin calculator — #{pages} pages, #{options[:trim]} trim, #{options[:paper]} paper" \
       "#{options[:bleed] ? ', bleed' : ', no bleed'}"
  puts ""
  if gutter
    puts "  Inside (gutter) margin minimum:  #{gutter}in"
  else
    puts "  Inside (gutter) margin minimum:  n/a (page count out of range)"
  end
  puts "  Outside/top/bottom minimum:      #{outside}in"
  puts ""
  if options[:buffer] > 0
    puts "  With your #{options[:buffer]}in safety buffer:"
    puts "    margin-inner: #{result[:recommended_margin_inner_in]}in" if result[:recommended_margin_inner_in]
    puts "    margin-outer: #{result[:recommended_margin_outer_in]}in"
    puts "    margin (top/bottom): #{result[:recommended_margin_top_bottom_in]}in"
    puts ""
  end
  puts "  Paste into <theme>-kdp-theme.yml:"
  puts "    page:"
  puts "      margin: [#{result[:recommended_margin_top_bottom_in]}in, #{result[:recommended_margin_outer_in]}in, " \
       "#{result[:recommended_margin_top_bottom_in]}in, #{result[:recommended_margin_outer_in]}in]"
  puts "      margin-inner: #{result[:recommended_margin_inner_in]}in" if result[:recommended_margin_inner_in]
  puts "      margin-outer: #{result[:recommended_margin_outer_in]}in"
  if result[:spine_width_in]
    puts ""
    puts "  Cover sizing (#{options[:paper]} paper):"
    puts "    spine width:    #{result[:spine_width_in]}in#{result[:spine_text_allowed] ? "" : "  (too thin for spine text, needs >= #{MIN_PAGES_FOR_SPINE_TEXT} pages)"}"
    puts "    full cover:     #{result[:cover_width_in]}in x #{result[:cover_height_in]}in (with the mandatory 0.125in cover bleed)"
  end
  unless warnings.empty?
    puts ""
    puts "  Warnings:"
    warnings.each { |w| puts "    - #{w}" }
  end
  puts ""
  puts "  Reminder: widening the gutter reflows text -> can change the page count ->"
  puts "  can shift which bracket you're in. Re-run with the new page count after a change."
end
