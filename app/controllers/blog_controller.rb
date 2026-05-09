class BlogController < ApplicationController
  include MarkdownHelper

  def index
    @blog_posts = BlogPost.published.recent
  end

  def show
    @blog_post = BlogPost.published.find_by!(slug: params[:id])
  end
end
