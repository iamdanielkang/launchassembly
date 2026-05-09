class SitemapController < ApplicationController
  def index
    @blog_posts = BlogPost.published.recent
    respond_to do |format|
      format.xml
    end
  end
end
