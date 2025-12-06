class MistralOcrService
  require 'net/http'
  require 'json'
  require 'uri'
  require 'tempfile'
  require 'base64'

  class << self
    def extract_text_from_file(file)
      return { error: 'File is required' } if file.blank?

      begin
        # Validate file before processing
        validation_result = validate_file(file)
        return validation_result if validation_result[:error]

        # Upload file to temporary storage for OCR processing
        temp_file = create_temp_file(file)
        
        begin
          # Make OCR request to Mistral API
          response = make_ocr_request(temp_file, file.original_filename)
          parse_ocr_response(response)
        ensure
          # Clean up temporary file
          temp_file.close
          temp_file.unlink
        end
      rescue => e
        Rails.logger.error "Mistral OCR error: #{e.message}"
        { error: "Failed to extract text from file: #{e.message}" }
      end
    end

    private

    def validate_file(file)
      # Check file size (10MB limit)
      if file.size > 10.megabytes
        return { error: 'File too large. Maximum size is 10MB.' }
      end

      # Check file type
      allowed_types = %w[
        application/pdf
        application/msword
        application/vnd.openxmlformats-officedocument.wordprocessingml.document
        image/jpeg
        image/jpg
        image/png
        image/gif
        text/plain
      ]

      unless allowed_types.include?(file.content_type)
        return { error: 'Unsupported file type. Please upload PDF, Word documents, images, or text files.' }
      end

      # Check file extension as additional validation
      allowed_extensions = %w[.pdf .doc .docx .jpg .jpeg .png .gif .txt]
      file_extension = File.extname(file.original_filename).downcase
      
      unless allowed_extensions.include?(file_extension)
        return { error: 'Unsupported file format. Please upload PDF, Word documents, images, or text files.' }
      end

      { success: true }
    end

    def create_temp_file(file)
      temp_file = Tempfile.new(['cv_upload', File.extname(file.original_filename)])
      temp_file.binmode
      temp_file.write(file.read)
      temp_file.rewind
      temp_file
    end

    def make_ocr_request(temp_file, original_filename)
      uri = URI(ocr_endpoint)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      http.read_timeout = 120 # 2 minute timeout for OCR processing

      request = Net::HTTP::Post.new(uri)
      request['Authorization'] = "Bearer #{api_key}"
      request['Content-Type'] = 'application/json'

      # Read file content and encode as base64
      file_content = temp_file.read
      base64_content = Base64.strict_encode64(file_content)
      
      # Build JSON payload matching your Python implementation
      payload = {
        "model" => "mistral-ocr-latest",
        "document" => {
          "document_url" => "data:application/pdf;base64,#{base64_content}",
          "type" => "document_url"
        }
      }

      request.body = payload.to_json

      Rails.logger.info "Making Mistral OCR request for file: #{original_filename}"
      response = http.request(request)
      
      Rails.logger.info "Mistral OCR response status: #{response.code}"
      
      unless response.code == '200'
        error_message = "OCR request failed with status #{response.code}"
        begin
          error_body = JSON.parse(response.body)
          error_message += ": #{error_body['error']}" if error_body['error']
        rescue JSON::ParserError
          error_message += ": #{response.body}"
        end
        raise error_message
      end

      JSON.parse(response.body)
    rescue Timeout::Error => e
      Rails.logger.error "Mistral OCR timeout: #{e.message}"
      raise "OCR processing timed out. Please try again with a smaller file."
    rescue JSON::ParserError => e
      Rails.logger.error "Mistral OCR JSON parse error: #{e.message}"
      raise "Invalid response from OCR service. Please try again."
    end

    def build_form_data(temp_file, original_filename)
      boundary = "----WebKitFormBoundary#{SecureRandom.hex(16)}"
      
      form_data = []
      form_data << "--#{boundary}"
      form_data << "Content-Disposition: form-data; name=\"file\"; filename=\"#{original_filename}\""
      form_data << "Content-Type: #{detect_content_type(original_filename)}"
      form_data << ""
      form_data << temp_file.read
      form_data << "--#{boundary}"
      form_data << "Content-Disposition: form-data; name=\"options\""
      form_data << "Content-Type: application/json"
      form_data << ""
      form_data << ocr_options.to_json
      form_data << "--#{boundary}--"
      
      form_data.join("\r\n")
    end

    def parse_ocr_response(response)
      # Extract text from OCR response - matching your Python implementation
      extracted_text = ""
      
      if response['pages'] && response['pages'].is_a?(Array)
        response['pages'].each_with_index do |page, page_idx|
          if page && page['markdown']
            extracted_text += "\n\n--- Page #{page_idx + 1} ---\n\n"
            extracted_text += page['markdown'] + "\n\n"
          end
        end
      end
      
      if extracted_text.blank?
        Rails.logger.error "No text extracted from OCR response"
        return { error: "No text could be extracted from the file. Please ensure the file contains readable text." }
      end

      # Clean up the extracted text
      cleaned_text = clean_extracted_text(extracted_text)
      
      Rails.logger.info "Successfully extracted #{cleaned_text.length} characters from OCR"
      { text: cleaned_text, confidence: 0.8 }
    end

    def clean_extracted_text(text)
      # Basic text cleaning
      text = text.to_s.strip
      
      # Remove excessive whitespace
      text = text.gsub(/\s+/, ' ')
      
      # Remove common OCR artifacts
      text = text.gsub(/[^\w\s@\.\-\+\/\(\)\[\]{}:;,!?]/, '')
      
      # Ensure proper line breaks for structured content
      text = text.gsub(/([.!?])\s+([A-Z])/, "\\1\n\\2")
      
      text
    end

    def detect_content_type(filename)
      extension = File.extname(filename).downcase
      
      case extension
      when '.pdf'
        'application/pdf'
      when '.doc'
        'application/msword'
      when '.docx'
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
      when '.jpg', '.jpeg'
        'image/jpeg'
      when '.png'
        'image/png'
      when '.gif'
        'image/gif'
      when '.txt'
        'text/plain'
      else
        'application/octet-stream'
      end
    end

    def ocr_options
      {
        # OCR processing options for Mistral
        language: 'en',
        preserve_layout: true,
        extract_tables: false,
        extract_figures: false,
        confidence_threshold: 0.7
      }
    end

    def ocr_endpoint
      ENV.fetch('MISTRAL_OCR_ENDPOINT', '').tap do |endpoint|
        raise "MISTRAL_OCR_ENDPOINT environment variable is not set" if endpoint.blank?
      end
    end

    def api_key
      ENV['MISTRAL_OCR_API_KEY'].tap do |key|
        raise "MISTRAL_OCR_API_KEY environment variable is not set" if key.blank?
      end
    end
  end
end
