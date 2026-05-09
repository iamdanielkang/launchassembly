class PagesController < ApplicationController
  def home
    @blog_posts = BlogPost.published.order(published_at: :desc).limit(6)
  end

  def ai
  end
end
