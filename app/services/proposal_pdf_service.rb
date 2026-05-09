require "open-uri"

class ProposalPdfService
  FONT_DIR = Rails.root.join("app", "assets", "fonts")

  def self.generate(proposal)
    contact = proposal.contact

    Prawn::Document.new(page_size: "A4", margin: [ 50, 50, 50, 50 ]) do |pdf|
      # Register DejaVu Sans for full UTF-8 support
      pdf.font_families.update(
        "DejaVu" => {
          normal: FONT_DIR.join("DejaVuSans.ttf").to_s,
          bold: FONT_DIR.join("DejaVuSans-Bold.ttf").to_s,
          italic: FONT_DIR.join("DejaVuSans-Oblique.ttf").to_s,
          bold_italic: FONT_DIR.join("DejaVuSans-BoldOblique.ttf").to_s
        }
      )
      pdf.font "DejaVu"

      # Title
      pdf.text proposal.title, size: 24, style: :bold, align: :center
      pdf.move_down 10

      # Date
      date = proposal.shared_at || proposal.updated_at
      pdf.text date.strftime("%d %B %Y"), size: 10, color: "999999", align: :center
      pdf.move_down 30

      pdf.stroke_horizontal_rule
      pdf.move_down 20

      # Render markdown body as PDF text
      render_markdown_to_pdf(pdf, proposal.body)
    end.render
  end

  private

  def self.render_markdown_to_pdf(pdf, markdown_text)
    lines = markdown_text.to_s.lines
    i = 0

    while i < lines.length
      line = lines[i].rstrip

      # Skip empty lines
      if line.strip.empty?
        pdf.move_down 8
        i += 1
        next
      end

      # Code block (fenced)
      if line.strip.start_with?("```")
        i += 1
        code_lines = []
        while i < lines.length && !lines[i].strip.start_with?("```")
          code_lines << lines[i].rstrip
          i += 1
        end
        i += 1 # skip closing ```
        render_code_block(pdf, code_lines)
        next
      end

      # Table detection
      if line.include?("|") && line.strip.start_with?("|")
        table_lines = []
        while i < lines.length && lines[i].strip.start_with?("|")
          table_lines << lines[i].rstrip
          i += 1
        end
        render_table(pdf, table_lines)
        next
      end

      # Headers
      if line.start_with?("######")
        pdf.text strip_markdown_inline(line.sub(/^######\s*/, "")), size: 11, style: :bold
        pdf.move_down 4
      elsif line.start_with?("#####")
        pdf.text strip_markdown_inline(line.sub(/^#####\s*/, "")), size: 12, style: :bold
        pdf.move_down 4
      elsif line.start_with?("####")
        pdf.text strip_markdown_inline(line.sub(/^####\s*/, "")), size: 13, style: :bold
        pdf.move_down 5
      elsif line.start_with?("###")
        pdf.move_down 6
        pdf.text strip_markdown_inline(line.sub(/^###\s*/, "")), size: 14, style: :bold
        pdf.move_down 5
      elsif line.start_with?("##")
        pdf.move_down 8
        pdf.text strip_markdown_inline(line.sub(/^##\s*/, "")), size: 16, style: :bold
        pdf.move_down 6
      elsif line.start_with?("#")
        pdf.move_down 10
        pdf.text strip_markdown_inline(line.sub(/^#\s*/, "")), size: 20, style: :bold
        pdf.move_down 8
      elsif line.start_with?("---") || line.start_with?("***") || line.start_with?("___")
        pdf.move_down 5
        pdf.stroke_horizontal_rule
        pdf.move_down 5
      elsif line.match?(/^\s*[-*+]\s/)
        # Unordered list item
        text = strip_markdown_inline(line.sub(/^\s*[-*+]\s*/, ""))
        indent = line.match(/^(\s*)/)[1].length
        pdf.indent(15 + indent * 5) do
          pdf.text "\u2022  #{text}", size: 10, leading: 3
        end
        pdf.move_down 2
      elsif line.match?(/^\s*\d+\.\s/)
        # Ordered list item
        text = line.sub(/^\s*(\d+\.)\s*/, "")
        number = line.match(/^\s*(\d+)\./)[1]
        pdf.indent(15) do
          pdf.text "#{number}.  #{strip_markdown_inline(text)}", size: 10, leading: 3
        end
        pdf.move_down 2
      elsif line.match?(/!\[.*?\]\(.+?\)/)
        # Image
        line.scan(/!\[.*?\]\((.+?)\)/).each do |match|
          embed_image(pdf, match[0])
        end
      elsif line.start_with?(">")
        # Blockquote
        text = strip_markdown_inline(line.sub(/^>\s*/, ""))
        pdf.indent(15) do
          pdf.text text, size: 10, style: :italic, color: "666666", leading: 3
        end
        pdf.move_down 3
      else
        # Regular paragraph text
        pdf.text strip_markdown_inline(line), size: 10, leading: 3
        pdf.move_down 3
      end

      i += 1
    end
  end

  def self.render_table(pdf, table_lines)
    return if table_lines.empty?

    rows = table_lines.map do |line|
      cells = line.strip.sub(/^\|/, "").sub(/\|$/, "").split("|").map(&:strip)
      cells.map { |c| strip_markdown_inline(c) }
    end

    # Remove separator row (e.g., |---|---|)
    rows.reject! { |row| row.all? { |cell| cell.match?(/\A[-:]+\z/) } }
    return if rows.empty?

    pdf.move_down 5
    pdf.table(rows, width: pdf.bounds.width, cell_style: { size: 9, padding: [ 4, 6, 4, 6 ] }) do |t|
      t.row(0).font_style = :bold
      t.row(0).background_color = "EEEEEE"
      t.cells.border_width = 0.5
      t.cells.border_color = "CCCCCC"
    end
    pdf.move_down 8
  end

  def self.render_code_block(pdf, code_lines)
    text = code_lines.join("\n")
    padding = 10

    pdf.move_down 5

    # Measure text height without rendering
    box = Prawn::Text::Box.new(text, at: [ padding, pdf.cursor ], width: pdf.bounds.width - (padding * 2), size: 8, leading: 2, document: pdf)
    box.render(dry_run: true)
    block_height = box.height + (padding * 2)

    # Draw background first
    pdf.fill_color "F5F5F5"
    pdf.fill_rectangle [ 0, pdf.cursor + padding ], pdf.bounds.width, block_height
    pdf.fill_color "333333"

    # Render the text on top
    pdf.indent(padding) do
      pdf.text text, size: 8, leading: 2
    end

    pdf.fill_color "000000"
    pdf.move_down 8
  end

  def self.embed_image(pdf, url)
    # Active Storage blob URLs are relative paths — resolve the blob directly
    if url.match?(%r{/rails/active_storage/blobs/redirect/([^/]+)})
      signed_id = url.match(%r{/rails/active_storage/blobs/redirect/([^/]+)})[1]
      blob = ActiveStorage::Blob.find_signed(signed_id)
      blob.open do |tempfile|
        pdf.image tempfile.path, fit: [ pdf.bounds.width, 400 ], position: :center
      end
    else
      image_data = URI.open(url).read
      pdf.image StringIO.new(image_data), fit: [ pdf.bounds.width, 400 ], position: :center
    end
    pdf.move_down 8
  rescue => e
    Rails.logger.warn("PDF image embed failed for #{url}: #{e.message}")
  end

  def self.strip_markdown_inline(text)
    text = text.gsub(/\*\*(.+?)\*\*/, '\1')  # bold
    text = text.gsub(/__(.+?)__/, '\1')        # bold alt
    text = text.gsub(/\*(.+?)\*/, '\1')        # italic
    text = text.gsub(/_(.+?)_/, '\1')          # italic alt
    text = text.gsub(/~~(.+?)~~/, '\1')        # strikethrough
    text = text.gsub(/`(.+?)`/, '\1')          # inline code
    text = text.gsub(/\[(.+?)\]\(.+?\)/, '\1') # links - keep text
    text = text.gsub(/!\[.*?\]\(.+?\)/, '')     # images - remove
    text.strip
  end
end
