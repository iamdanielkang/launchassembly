module MarkdownHelper
  class TailwindRenderer < Redcarpet::Render::HTML
    def header(text, level)
      classes = case level
      when 1 then "text-3xl font-semibold tracking-tight text-cream mt-14 mb-5"
      when 2 then "text-2xl font-semibold tracking-tight text-cream mt-12 mb-5"
      when 3 then "text-xl font-semibold tracking-tight text-cream mt-10 mb-4"
      else "text-lg font-semibold text-cream mt-8 mb-3"
      end
      "<h#{level} class=\"#{classes}\">#{text}</h#{level}>"
    end

    def paragraph(text)
      "<p class=\"text-lg text-slate-300 leading-8 mb-7\">#{text}</p>"
    end

    def list(contents, list_type)
      tag = list_type == :ordered ? "ol" : "ul"
      style = list_type == :ordered ? "decimal" : "disc"
      "<#{tag} class=\"text-lg text-slate-300 leading-8 mb-7 ml-5 list-#{style} marker:text-slate-600\">#{contents}</#{tag}>"
    end

    def list_item(text, _list_type)
      "<li class=\"mb-2.5 pl-1.5\">#{text}</li>"
    end

    def block_quote(quote)
      "<blockquote class=\"border-l-2 border-amber-500/40 pl-6 my-9 text-lg text-slate-400 italic leading-8\">#{quote}</blockquote>"
    end

    def block_code(code, _language)
      "<pre class=\"bg-slate-900 border border-slate-800/60 rounded-lg p-5 text-[0.9375rem] text-slate-300 overflow-x-auto mb-7 leading-7\"><code>#{code}</code></pre>"
    end

    def codespan(code)
      "<code class=\"bg-slate-800/80 text-amber-400 text-[0.9375rem] px-1.5 py-0.5 rounded\">#{code}</code>"
    end

    def image(link, title, alt_text)
      title_attr = title ? " title=\"#{title}\"" : ""
      "<figure class=\"my-10\"><img src=\"#{link}\" alt=\"#{alt_text}\"#{title_attr} class=\"rounded-lg max-w-full outline-1 -outline-offset-1 outline-white/10\" loading=\"lazy\" /></figure>"
    end

    def hrule
      "<hr class=\"border-slate-800/60 my-12\" />"
    end

    def table(header, body)
      "<div class=\"overflow-x-auto mb-7 rounded-lg border border-slate-800/60\"><table class=\"w-full text-base text-slate-300\"><thead class=\"bg-slate-900/50 border-b border-slate-800/60\">#{header}</thead><tbody class=\"divide-y divide-slate-800/40\">#{body}</tbody></table></div>"
    end

    def table_row(content)
      "<tr>#{content}</tr>"
    end

    def table_cell(content, alignment, header)
      tag = header ? "th" : "td"
      align = alignment ? " style=\"text-align:#{alignment}\"" : ""
      css = header ? "text-cream font-medium py-3 px-4 text-left" : "py-3 px-4"
      "<#{tag} class=\"#{css}\"#{align}>#{content}</#{tag}>"
    end

    def footnotes(content)
      "<div class=\"footnotes mt-14 pt-8 border-t border-slate-800/60 text-base text-slate-400\"><ol class=\"list-decimal ml-5 space-y-3\">#{content}</ol></div>"
    end

    def footnote_def(content, num)
      inner = content.sub(/\A<p[^>]*>/, "").sub(/<\/p>\s*\z/, "")
      "<li id=\"fn#{num}\" class=\"leading-relaxed\">#{inner} <a href=\"#fnref#{num}\" class=\"text-amber-500 hover:text-amber-400\" rev=\"footnote\">↩</a></li>"
    end

    def footnote_ref(num)
      "<sup id=\"fnref#{num}\"><a href=\"#fn#{num}\" class=\"text-amber-500 hover:text-amber-400\" rel=\"footnote\">#{num}</a></sup>"
    end
  end

  def render_markdown(text)
    renderer = TailwindRenderer.new(hard_wrap: true, link_attributes: { target: "_blank", rel: "noopener noreferrer" })
    markdown = Redcarpet::Markdown.new(renderer,
      autolink: true,
      tables: true,
      fenced_code_blocks: true,
      strikethrough: true,
      highlight: true,
      no_intra_emphasis: true,
      footnotes: true
    )
    sanitize(markdown.render(text.to_s), tags: %w[h1 h2 h3 h4 h5 h6 p ul ol li a img pre code blockquote em strong del mark br hr table thead tbody tr th td div sup],
      attributes: %w[href src alt title target rel rev id class style loading])
  end
end
