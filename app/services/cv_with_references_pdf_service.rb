class CvWithReferencesPdfService
  require 'combine_pdf'
  require 'prawn'
  require 'mini_magick'
  require 'tempfile'

  class << self
    def create_combined_pdf(cv, cv_pdf_content)
      begin
        # Initialize the combined PDF with the CV
        combined_pdf = CombinePDF.parse(cv_pdf_content)
        
        # Add separator page before references
        if cv.has_any_references?
          separator_pdf = create_references_separator_page(cv)
          combined_pdf << separator_pdf
        end
        
        # Process each section's references
        add_section_references(combined_pdf, cv.cv_experience_entries, "Work Experience")
        add_section_references(combined_pdf, cv.cv_education_entries, "Education")
        add_section_references(combined_pdf, cv.cv_activity_entries, "Activities & Projects")
        
        # Generate the final PDF
        combined_pdf.to_pdf
      rescue => e
        Rails.logger.error "Failed to create combined PDF: #{e.message}"
        raise e
      end
    end
    
    private
    
    def add_section_references(combined_pdf, entries, section_name)
      entries_with_refs = entries.select(&:has_references?)
      return if entries_with_refs.empty?
      
      # Add section header page
      section_header_pdf = create_section_header_page(section_name)
      combined_pdf << section_header_pdf
      
      entries_with_refs.each_with_index do |entry, entry_index|
        # Add entry header page
        entry_header_pdf = create_entry_header_page(entry, section_name, entry_index + 1)
        combined_pdf << entry_header_pdf
        
        # Add all reference documents for this entry
        entry.reference_documents.ordered.each_with_index do |ref_doc, doc_index|
          begin
            pdf_content = convert_reference_to_pdf(ref_doc)
            if pdf_content
              # Add document title page
              title_page_pdf = create_document_title_page(ref_doc, doc_index + 1)
              combined_pdf << title_page_pdf
              
              # Add the actual document
              document_pdf = CombinePDF.parse(pdf_content)
              combined_pdf << document_pdf
            end
          rescue => e
            Rails.logger.error "Failed to add reference document #{ref_doc.id}: #{e.message}"
            # Add error page instead of failing completely
            error_page_pdf = create_error_page(ref_doc, e.message)
            combined_pdf << error_page_pdf
          end
        end
      end
    end
    
    def convert_reference_to_pdf(ref_doc)
      begin
        # Download the file content from Azure
        file_content = AzureBlobService.download_content(ref_doc.azure_blob_key, ref_doc.azure_container)
        
        case ref_doc.content_type
        when 'application/pdf'
          # Already a PDF, return as-is
          file_content
        when /^image\//
          # Convert image to PDF
          convert_image_to_pdf(file_content, ref_doc.original_filename)
        when 'text/plain'
          # Convert text to PDF
          convert_text_to_pdf(file_content, ref_doc.title)
        else
          # For Word documents and other formats, create a placeholder PDF
          create_placeholder_pdf(ref_doc)
        end
      rescue => e
        Rails.logger.error "Failed to convert reference document #{ref_doc.id} to PDF: #{e.message}"
        create_error_pdf(ref_doc, e.message)
      end
    end
    
    def convert_image_to_pdf(image_content, filename)
      Tempfile.create(['ref_image', File.extname(filename)]) do |temp_image|
        temp_image.binmode
        temp_image.write(image_content)
        temp_image.rewind
        
        # Use MiniMagick to get image dimensions
        image = MiniMagick::Image.open(temp_image.path)
        
        # Create PDF with Prawn
        Prawn::Document.new(page_size: 'A4', margin: 36) do |pdf|
          # Calculate dimensions to fit on page while maintaining aspect ratio
          page_width = pdf.bounds.width
          page_height = pdf.bounds.height
          
          image_width = image.width.to_f
          image_height = image.height.to_f
          
          # Calculate scaling to fit within page bounds
          width_scale = page_width / image_width
          height_scale = page_height / image_height
          scale = [width_scale, height_scale, 1.0].min
          
          final_width = image_width * scale
          final_height = image_height * scale
          
          # Center the image on the page
          x = (page_width - final_width) / 2
          y = pdf.bounds.height - (page_height - final_height) / 2
          
          pdf.image temp_image.path, at: [x, y], width: final_width, height: final_height
        end.render
      end
    end
    
    def convert_text_to_pdf(text_content, title)
      Prawn::Document.new(page_size: 'A4', margin: 72) do |pdf|
        pdf.font_size 16
        pdf.text title, style: :bold
        pdf.move_down 20
        
        pdf.font_size 11
        pdf.text text_content, leading: 3
      end.render
    end
    
    def create_placeholder_pdf(ref_doc)
      Prawn::Document.new(page_size: 'A4', margin: 72) do |pdf|
        pdf.font_size 20
        pdf.text "Document Not Available", style: :bold, align: :center
        pdf.move_down 40
        
        pdf.font_size 14
        pdf.text "Document Details:", style: :bold
        pdf.move_down 15
        
        pdf.font_size 12
        pdf.text "Title: #{ref_doc.title}"
        pdf.text "Type: #{ref_doc.document_type_human}"
        pdf.text "Filename: #{ref_doc.original_filename}"
        pdf.text "Size: #{ref_doc.file_size_human}"
        pdf.move_down 20
        
        pdf.font_size 11
        pdf.text "This document type (#{ref_doc.content_type}) cannot be automatically converted to PDF."
        pdf.text "Please download the original file separately if needed."
        
        if ref_doc.description.present?
          pdf.move_down 20
          pdf.font_size 12
          pdf.text "Description:", style: :bold
          pdf.move_down 5
          pdf.font_size 11
          pdf.text ref_doc.description
        end
      end.render
    end
    
    def create_error_pdf(ref_doc, error_message)
      Prawn::Document.new(page_size: 'A4', margin: 72) do |pdf|
        pdf.font_size 20
        pdf.text "Document Error", style: :bold, align: :center
        pdf.move_down 40
        
        pdf.font_size 14
        pdf.text "Document Details:", style: :bold
        pdf.move_down 15
        
        pdf.font_size 12
        pdf.text "Title: #{ref_doc.title}"
        pdf.text "Filename: #{ref_doc.original_filename}"
        pdf.move_down 20
        
        pdf.font_size 11
        pdf.text "Error: #{error_message}"
        pdf.move_down 10
        pdf.text "Please contact support if this issue persists."
      end.render
    end
    
    def create_references_separator_page(cv)
      pdf_content = Prawn::Document.new(page_size: 'A4', margin: 72) do |pdf|
        pdf.move_down 200
        
        pdf.font_size 28
        pdf.text "Reference Documents", style: :bold, align: :center
        pdf.move_down 40
        
        pdf.font_size 16
        pdf.text "for", align: :center
        pdf.move_down 20
        
        pdf.font_size 20
        pdf.text cv.title, style: :bold, align: :center
        pdf.move_down 60
        
        # Statistics
        total_refs = cv.total_references_count
        pdf.font_size 14
        pdf.text "This document contains #{total_refs} reference document#{'s' if total_refs != 1}", align: :center
        pdf.text "organized by CV section", align: :center
        
        pdf.move_down 40
        pdf.font_size 11
        pdf.text "Generated on #{Time.current.strftime('%B %d, %Y at %I:%M %p')}", align: :center
      end.render
      
      CombinePDF.parse(pdf_content)
    end
    
    def create_section_header_page(section_name)
      pdf_content = Prawn::Document.new(page_size: 'A4', margin: 72) do |pdf|
        pdf.move_down 250
        
        pdf.font_size 24
        pdf.text section_name, style: :bold, align: :center
        pdf.move_down 20
        
        pdf.font_size 14
        pdf.text "Reference Documents", align: :center
      end.render
      
      CombinePDF.parse(pdf_content)
    end
    
    def create_entry_header_page(entry, section_name, entry_number)
      pdf_content = Prawn::Document.new(page_size: 'A4', margin: 72) do |pdf|
        pdf.move_down 150
        
        pdf.font_size 18
        pdf.text "#{section_name} Entry ##{entry_number}", style: :bold, align: :center
        pdf.move_down 30
        
        pdf.font_size 16
        pdf.text entry_title(entry), style: :bold, align: :center
        pdf.move_down 20
        
        pdf.font_size 12
        pdf.text entry_subtitle(entry), align: :center
        
        pdf.move_down 40
        pdf.font_size 11
        pdf.text "Reference Documents: #{entry.references_count}", align: :center
      end.render
      
      CombinePDF.parse(pdf_content)
    end
    
    def create_document_title_page(ref_doc, doc_number)
      pdf_content = Prawn::Document.new(page_size: 'A4', margin: 72) do |pdf|
        pdf.move_down 200
        
        pdf.font_size 20
        pdf.text "Document ##{doc_number}", style: :bold, align: :center
        pdf.move_down 30
        
        pdf.font_size 16
        pdf.text ref_doc.title, style: :bold, align: :center
        pdf.move_down 20
        
        pdf.font_size 12
        pdf.text ref_doc.document_type_human, align: :center
        
        if ref_doc.description.present?
          pdf.move_down 30
          pdf.font_size 11
          pdf.text ref_doc.description, align: :center
        end
        
        pdf.move_down 40
        pdf.font_size 10
        pdf.text "Filename: #{ref_doc.original_filename}", align: :center
        pdf.text "Size: #{ref_doc.file_size_human}", align: :center
      end.render
      
      CombinePDF.parse(pdf_content)
    end
    
    def entry_title(entry)
      if entry.respond_to?(:job_title)
        "#{entry.job_title} at #{entry.company}"
      elsif entry.respond_to?(:institution)
        "#{entry.program_name || 'Studies'} at #{entry.institution}"
      elsif entry.respond_to?(:organization)
        "#{entry.role || 'Activity'} at #{entry.organization}"
      else
        entry.title || "Entry"
      end
    end
    
    def entry_subtitle(entry)
      dates = []
      dates << "#{entry.start_month}/#{entry.start_year}" if entry.start_year
      dates << (entry.is_current ? "Present" : "#{entry.end_month}/#{entry.end_year}") if entry.end_year || entry.is_current
      
      subtitle = dates.join(" - ")
      subtitle += " • #{entry.location}" if entry.location.present?
      subtitle
    end
  end
end