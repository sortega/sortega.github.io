# Adds native lazy loading to images in rendered posts and pages.
Jekyll::Hooks.register [:posts, :pages], :post_convert do |doc|
  next unless doc.output_ext == ".html"

  doc.content = doc.content.gsub(/<img (?![^>]*\bloading=)/, '<img loading="lazy" ')
end
