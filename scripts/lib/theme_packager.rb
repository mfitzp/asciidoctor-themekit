# frozen_string_literal: true

# Shared logic for zipping a single theme folder (+ its rendered previews)
# into an already-open Zip::File, nested under "<theme>/". Used by both
# package.rb (one theme) and package_bundle.rb (every theme, one zip).

require "pathname"

module ThemePackager
  EXCLUDE = [".DS_Store", "Thumbs.db", ".gitkeep"].freeze

  # Adds themes/<theme>/'s files, plus out/<theme>.pdf and out/<theme>-kdp.pdf
  # (renamed to preview.pdf / preview-kdp.pdf), into `zip` under "<theme>/".
  # Aborts with a clear message if the preview PDFs aren't built yet.
  def self.add_theme!(zip, root:, theme:)
    theme_dir = File.join(root, "themes", theme)
    abort "no such theme: #{theme_dir}" unless File.directory?(theme_dir)

    base = Pathname.new(theme_dir)
    Dir.glob(File.join(theme_dir, "**", "**")).sort.each do |path|
      next if File.directory?(path)
      next if EXCLUDE.include?(File.basename(path))
      # Any *.pdf sitting directly in a theme folder is a stray build artifact
      # from someone running `make build` by hand in there (buyer-facing
      # Makefile, or our own manual testing) — never intentional source. The
      # two real previews are added explicitly below, from out/, not globbed.
      next if path.end_with?(".pdf")

      rel = Pathname.new(path).relative_path_from(base).to_s
      zip.add(File.join(theme, rel), path)
    end

    out_dir = File.join(root, "out")
    { "#{theme}.pdf" => "preview.pdf", "#{theme}-kdp.pdf" => "preview-kdp.pdf" }.each do |src_name, dest_name|
      src = File.join(out_dir, src_name)
      unless File.exist?(src)
        abort "missing #{src} — run via `make package`/`make bundle` (not a script directly) so previews build first"
      end

      zip.add(File.join(theme, dest_name), src)
    end
  end

  # Every real theme folder under themes/, excluding the _template scaffold.
  def self.all_themes(root)
    themes_dir = File.join(root, "themes")
    Dir.children(themes_dir)
       .select { |d| File.directory?(File.join(themes_dir, d)) && d != "_template" }
       .sort
  end
end
