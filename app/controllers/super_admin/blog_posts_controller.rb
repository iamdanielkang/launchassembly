class SuperAdmin::BlogPostsController < SuperAdmin::BaseController
  before_action :set_blog_post, only: [ :show, :edit, :update, :destroy, :publish, :unpublish ]
  include MarkdownHelper

  def index
    @blog_posts = BlogPost.order(created_at: :desc)
  end

  def new
    @blog_post = BlogPost.new
  end

  def create
    @blog_post = BlogPost.new(blog_post_params)
    if @blog_post.save
      redirect_to super_admin_blog_posts_path, notice: "Blog post created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def edit
  end

  def update
    if @blog_post.update(blog_post_params)
      redirect_to super_admin_blog_post_path(@blog_post), notice: "Blog post updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @blog_post.destroy!
    redirect_to super_admin_blog_posts_path, notice: "Blog post deleted."
  end

  def preview
    rendered = render_markdown(params[:body] || "")
    render html: rendered.html_safe, layout: false
  end

  def publish
    @blog_post.update!(published_at: Time.current)
    redirect_to super_admin_blog_post_path(@blog_post), notice: "Blog post published."
  end

  def unpublish
    @blog_post.update!(published_at: nil)
    redirect_to super_admin_blog_post_path(@blog_post), notice: "Blog post unpublished."
  end

  private

  def set_blog_post
    @blog_post = BlogPost.find_by!(slug: params[:id])
  end

  def blog_post_params
    params.require(:blog_post).permit(:title, :slug, :body, :meta_description)
  end
end
