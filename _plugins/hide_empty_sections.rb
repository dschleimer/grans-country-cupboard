# Recipe files keep all four H2 sections even when one has nothing in it, using
# a lone "*" bullet (or a table with no rows) as a placeholder.  Rendered as-is,
# that shows up as a heading followed by a stray asterisk, an empty bullet, or
# raw table markup.  Drop those sections from the rendered page instead.
module HideEmptySections
    SECTION = %r{<h2\b[^>]*>.*?</h2>.*?(?=<h2\b|\z)}m
    HEADING = %r{\A<h2\b[^>]*>.*?</h2>}m
    # A table with only a header row isn't a table to kramdown, so it comes out
    # as a paragraph of pipes and dashes.
    HEADER_ONLY_TABLE = %r{<p>\s*\|\s*Ingredient\s*\|\s*Amount\s*\|\s*Notes\s*\|\s*\|[\s|:\-–—]*</p>}

    def self.strip(html)
        html.gsub(SECTION) { |section| empty?(section) ? "" : section }
    end

    def self.empty?(section)
        body = section.sub(HEADING, "").gsub(HEADER_ONLY_TABLE, "")
        return false if body =~ /<img\b/
        body.gsub(/<[^>]+>/, "").delete("*").strip.empty?
    end
end

Jekyll::Hooks.register :book_recipes, :post_convert do |doc|
    doc.content = HideEmptySections.strip(doc.content)
end
