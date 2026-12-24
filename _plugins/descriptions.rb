# jekyll-seo-tag falls back to a page's excerpt for its meta description.  Our
# collection pages open with a heading or navigation links, so their excerpts
# are things like "Ingredients".  Describe those pages by their title instead.
Jekyll::Hooks.register :documents, :pre_render do |doc|
    doc.data["description"] ||= doc.data["title"]
end
