# frozen_string_literal: true

# Scaffold a new theme from themes/_template/.
#
#   ruby scripts/new_theme.rb <theme-name>
#
# Copies themes/_template/ to themes/<theme-name>/, renaming the theme YAML to
# <theme-name>-theme.yml and substituting the name placeholder in file contents.

require "fileutils"

ROOT = File.expand_path("..", __dir__)
name = ARGV[0]

abort "usage: ruby scripts/new_theme.rb <theme-name>" if name.nil? || name.empty?
unless name =~ /\A[a-z0-9][a-z0-9_-]*\z/
  abort "theme name must be lowercase alphanumeric with - or _ (got: #{name.inspect})"
end

src = File.join(ROOT, "themes", "_template")
dst = File.join(ROOT, "themes", name)
abort "template not found: #{src}" unless File.directory?(src)
abort "theme already exists: #{dst}" if File.exist?(dst)

FileUtils.cp_r(src, dst)

# Rename each scaffold YAML, swapping the "_template" prefix for the theme name:
#   _template-theme.yml      -> <name>-theme.yml
#   _template-kdp-theme.yml  -> <name>-kdp-theme.yml
Dir.glob(File.join(dst, "_template*.yml")).each do |old_yml|
  new_yml = File.join(dst, File.basename(old_yml).sub("_template", name))
  FileUtils.mv(old_yml, new_yml)
end

# Substitute the __THEME_NAME__ placeholder in text files.
Dir.glob(File.join(dst, "**", "*")).each do |path|
  next if File.directory?(path)
  next unless path =~ /\.(yml|rb|md|adoc|svg)\z/

  content = File.read(path)
  content = content.gsub("__THEME_NAME__", name)
  File.write(path, content)
end

puts "Created themes/#{name}/"
puts "  - #{name}-theme.yml       (screen / digital)"
puts "  - #{name}-kdp-theme.yml   (print / KDP variant)"
puts "  - extensions.rb"
puts "  - example-book.adoc       (buyer-facing starter book)"
puts "  - Makefile                (buyer-facing build — works standalone, no edits needed)"
puts "Render it with:  make build THEME=#{name}   (or make kdp THEME=#{name})"
puts "Don't forget to replace cover.svg and themes/#{name}/README.md with real content."
