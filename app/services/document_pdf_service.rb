class DocumentPdfService
  FONT_PATH = Rails.root.join("app/assets/fonts/DancingScript-Regular.ttf").to_s

  def self.generate(document)
    Prawn::Document.new(page_size: "A4", margin: [ 50, 50, 50, 50 ]) do |pdf|
      pdf.font_families.update(
        "DancingScript" => { normal: FONT_PATH }
      )

      # Title
      pdf.text document.title, size: 24, style: :bold, align: :center
      pdf.move_down 10

      # Date
      date = document.shared_at || document.updated_at
      pdf.text date.strftime("%d %B %Y"), size: 10, color: "999999", align: :center
      pdf.move_down 30

      pdf.stroke_horizontal_rule
      pdf.move_down 20

      # Render markdown body
      render_markdown_to_pdf(pdf, document.body)

      if document.requires_signature?
        pdf.move_down 20
        pdf.stroke_horizontal_rule
        pdf.move_down 20

        if document.signed?
          pdf.text "SIGNED:", size: 10, style: :bold
          pdf.move_down 10

          pdf.font("DancingScript") do
            pdf.text document.signee_name, size: 28
          end

          pdf.move_down 10
          pdf.text "Name: #{document.signee_name}", size: 10
          pdf.text "Date: #{document.signed_at.strftime('%B %d, %Y at %H:%M UTC')}", size: 10
        else
          pdf.text "AWAITING SIGNATURE", size: 12, style: :bold, color: "999999", align: :center
        end
      end
    end.render
  end

  private

  def self.render_markdown_to_pdf(pdf, markdown_text)
    lines = markdown_text.to_s.lines

    lines.each do |line|
      line = line.rstrip

      if line.strip.empty?
        pdf.move_down 8
        next
      end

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
        text = strip_markdown_inline(line.sub(/^\s*[-*+]\s*/, ""))
        pdf.indent(15) do
          pdf.text "\u2022  #{text}", size: 10, leading: 3
        end
        pdf.move_down 2
      elsif line.match?(/^\s*\d+\.\s/)
        text = line.sub(/^\s*(\d+\.)\s*/, "")
        number = line.match(/^\s*(\d+)\./)[1]
        pdf.indent(15) do
          pdf.text "#{number}.  #{strip_markdown_inline(text)}", size: 10, leading: 3
        end
        pdf.move_down 2
      elsif line.start_with?(">")
        text = strip_markdown_inline(line.sub(/^>\s*/, ""))
        pdf.indent(15) do
          pdf.text text, size: 10, style: :italic, color: "666666", leading: 3
        end
        pdf.move_down 3
      else
        pdf.text strip_markdown_inline(line), size: 10, leading: 3
        pdf.move_down 3
      end
    end
  end

  def self.strip_markdown_inline(text)
    text = text.gsub(/\*\*(.+?)\*\*/, '\1')
    text = text.gsub(/__(.+?)__/, '\1')
    text = text.gsub(/\*(.+?)\*/, '\1')
    text = text.gsub(/_(.+?)_/, '\1')
    text = text.gsub(/~~(.+?)~~/, '\1')
    text = text.gsub(/`(.+?)`/, '\1')
    text = text.gsub(/\[(.+?)\]\(.+?\)/, '\1')
    text = text.gsub(/!\[.*?\]\(.+?\)/, '')
    # Replace Unicode characters incompatible with Prawn's built-in fonts (Windows-1252)
    text = text.gsub(/[\u202F\u2007\u2009\u200A\u200B\u00A0]/, " ")
    text = text.gsub(/[\u2013\u2014]/, "-")
    text = text.gsub(/[\u2018\u2019\u201A]/, "'")
    text = text.gsub(/[\u201C\u201D\u201E]/, '"')
    text = text.gsub(/\u2026/, "...")
    text = text.gsub(/\u2022/, "-")
    text.strip
  end
end
