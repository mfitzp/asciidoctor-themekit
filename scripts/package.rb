# frozen_string_literal: true

# Package a theme folder into a distributable zip archive.
#
#   ruby scripts/package.rb <theme-name>
#
# Produces out/<theme-name>.zip containing the contents of themes/<theme-name>/
# (theme YAML, extensions.rb, fonts/, buyer Makefile, README) plus a freshly-
# rendered preview PDF (screen + KDP), so a buyer can see what the theme looks
# like without building it themselves. Excludes editor/OS cruft.
#
# Expects out/<theme-name>.pdf and out/<theme-name>-kdp.pdf to already exist —
# the Makefile's `package` target builds both first (`package: build kdp`), so
# run via `make package THEME=<name>`, not this script directly, to guarantee
# a fresh preview.

require "zip"
require "fileutils"
require_relative "lib/theme_packager"

ROOT  = File.expand_path("..", __dir__)
theme = ARGV[0]

abort "usage: ruby scripts/package.rb <theme-name>" if theme.nil? || theme.empty?

out_dir = File.join(ROOT, "out")
FileUtils.mkdir_p(out_dir) unless Dir.exist?(out_dir)
zip_path = File.join(out_dir, "#{theme}.zip")
File.delete(zip_path) if File.exist?(zip_path)

Zip::File.open(zip_path, create: true) do |zip|
  ThemePackager.add_theme!(zip, root: ROOT, theme: theme)
end

puts "Packaged #{zip_path}"
