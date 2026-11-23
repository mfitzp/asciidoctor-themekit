# frozen_string_literal: true

# Package every theme into ONE distributable zip — the combined product sold
# as a single bundle.
#
#   ruby scripts/package_bundle.rb
#
# Produces out/asciidoctor-themekit-bundle.zip containing every real theme
# folder (excluding the _template scaffold) nested under its own name — same
# contents as each theme's individual `make package` zip, including rendered
# previews — plus themes/README.md, themes/Makefile, and kdp_margins.rb at
# the bundle root. kdp_margins.rb is bundle-only (not in individual theme
# zips) since it's a cross-theme tool, not tied to any one theme.
#
# Expects every theme's out/<name>.pdf and out/<name>-kdp.pdf to already
# exist — the Makefile's `bundle` target builds all of them first
# (`bundle: all`), so run via `make bundle`, not this script directly, to
# guarantee fresh previews.

require "zip"
require "fileutils"
require_relative "lib/theme_packager"

ROOT = File.expand_path("..", __dir__)

out_dir = File.join(ROOT, "out")
FileUtils.mkdir_p(out_dir) unless Dir.exist?(out_dir)
zip_path = File.join(out_dir, "asciidoctor-themekit-bundle.zip")
File.delete(zip_path) if File.exist?(zip_path)

themes = ThemePackager.all_themes(ROOT)
abort "no themes found under themes/" if themes.empty?

Zip::File.open(zip_path, create: true) do |zip|
  themes.each { |theme| ThemePackager.add_theme!(zip, root: ROOT, theme: theme) }

  # Bundle-root files, not nested under any theme.
  zip.add("README.md", File.join(ROOT, "themes", "README.md"))
  zip.add("Makefile", File.join(ROOT, "themes", "Makefile"))
  zip.add("kdp_margins.rb", File.join(ROOT, "scripts", "kdp_margins.rb"))
end

puts "Packaged #{zip_path} (#{themes.size} themes: #{themes.join(', ')})"
