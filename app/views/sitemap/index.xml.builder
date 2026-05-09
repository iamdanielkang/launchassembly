xml.instruct! :xml, version: "1.0", encoding: "UTF-8"
xml.urlset xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9" do
  xml.url do
    xml.loc root_url
    xml.changefreq "weekly"
    xml.priority "1.0"
  end

  xml.url do
    xml.loc url_for(controller: "pages", action: "ai", only_path: false)
    xml.changefreq "monthly"
    xml.priority "0.8"
  end

  xml.url do
    xml.loc blog_index_url
    xml.changefreq "weekly"
    xml.priority "0.8"
  end

  @blog_posts.each do |post|
    xml.url do
      xml.loc blog_url(post)
      xml.lastmod post.updated_at.to_date.iso8601
      xml.changefreq "monthly"
      xml.priority "0.7"
    end
  end
end
