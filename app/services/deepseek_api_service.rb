class DeepseekApiService
  require 'net/http'
  require 'json'
  require 'uri'

  class << self
    def extract_cv_data(ocr_text)
      return { error: 'OCR text is empty' } if ocr_text.blank?

      begin
        response = make_api_request(ocr_text)
        parse_response(response)
      rescue => e
        Rails.logger.error "DeepSeek API error: #{e.message}"
        { error: "Failed to extract CV data: #{e.message}" }
      end
    end

    private

    def make_api_request(ocr_text)
      uri = URI(api_endpoint)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      http.read_timeout = 60 # 60 second timeout for LLM processing

      request = Net::HTTP::Post.new(uri)
      request['Authorization'] = "Bearer #{api_key}"
      request['Content-Type'] = 'application/json'
      request.body = build_request_body(ocr_text)

      Rails.logger.info "Making DeepSeek API request for CV extraction"
      response = http.request(request)
      
      Rails.logger.info "DeepSeek API response status: #{response.code}"
      
      unless response.code == '200'
        raise "API request failed with status #{response.code}: #{response.body}"
      end

      JSON.parse(response.body)
    rescue Net::TimeoutError => e
      Rails.logger.error "DeepSeek API timeout: #{e.message}"
      raise "Request timed out. Please try again with a smaller file."
    rescue JSON::ParserError => e
      Rails.logger.error "DeepSeek API JSON parse error: #{e.message}"
      raise "Invalid response from AI service. Please try again."
    end

    def build_request_body(ocr_text)
      {
        model: model_name,
        messages: [
          {
            role: "system",
            content: system_prompt
          },
          {
            role: "user", 
            content: "CV Text:\n#{ocr_text}\n\nReturn ONLY valid JSON, no additional text."
          }
        ],
        temperature: 0.1, # Low temperature for consistent extraction
        max_tokens: 4000, # Sufficient for structured CV data
        stream: false,
        response_format: {
          type: "json_object"
        }
      }.to_json
    end

    def parse_response(response)
      content = response.dig('choices', 0, 'message', 'content')
      
      if content.blank?
        Rails.logger.error "Empty response from DeepSeek API"
        return { error: "No data extracted from CV" }
      end

      # Parse the JSON response from the LLM
      begin
        extracted_data = JSON.parse(content)
        Rails.logger.info "Successfully extracted CV data from DeepSeek API"
        extracted_data
      rescue JSON::ParserError => e
        Rails.logger.error "Failed to parse LLM response as JSON: #{e.message}"
        Rails.logger.error "Raw response: #{content}"
        { error: "Failed to parse extracted data. Please try again." }
      end
    end

    def system_prompt
      <<~PROMPT
        You are a CV data extraction expert. Extract the following information from the CV text below and return it as valid JSON.

        IMPORTANT: Return ONLY valid JSON format, no markdown code blocks or additional text.

        Required JSON structure:
        {
          "personal_info": {
            "full_name": "string",
            "email": "string",
            "phone": "string", 
            "location": "string",
            "website": "string (optional)",
            "linkedin_url": "string (optional)",
            "github_url": "string (optional)",
            "professional_summary": "string (optional)"
          },
          "education_list": [
            {
              "institution": "string",
              "location": "string",
              "program_name": "string",
              "program_type": "string (e.g., Bachelor's, Master's)",
              "field_of_study": "string (optional)",
              "gpa": "string (optional)",
              "start_month": integer (1-12),
              "start_year": integer (YYYY),
              "end_month": integer (1-12),
              "end_year": integer (YYYY),
              "is_current": boolean,
              "bullet_points": ["string array of achievements"]
            }
          ],
          "experience_list": [
            {
              "job_title": "string",
              "company": "string",
              "company_url": "string (optional)",
              "location": "string",
              "employment_type": "string (Full-time, Internship, etc.)",
              "company_description": "string (optional)",
              "start_month": integer (1-12),
              "start_year": integer (YYYY),
              "end_month": integer (1-12),
              "end_year": integer (YYYY),
              "is_current": boolean,
              "bullet_points": ["string array of responsibilities"],
              "highlighted_skills": ["string array (optional)"],
              "highlighted_projects": ["string array (optional)"]
            }
          ],
          "activities_list": [
            {
              "organization": "string",
              "role": "string",
              "location": "string (optional)",
              "activity_type": "string (e.g., Volunteer, Club, Sports)",
              "url": "string (optional)",
              "start_month": integer (1-12),
              "start_year": integer (YYYY),
              "end_month": integer (1-12),
              "end_year": integer (YYYY),
              "is_current": boolean,
              "bullet_points": ["string array of activities"]
            }
          ],
          "skill_categories_list": [
            {
              "category_name": "string (e.g., Technical Skills, Languages)",
              "content": "string (comma-separated skills)"
            }
          ]
        }

        Important extraction rules:
        - If a field is not found, use null for optional fields or empty string/array for required fields
        - Parse dates carefully (current positions should have is_current: true and no end date)
        - Keep bullet points concise and action-oriented
        - Preserve the professional tone from the original CV
        - If GPA is in X.X/4.0 format, extract just the X.X part
        - Extract LinkedIn URLs in format: https://linkedin.com/in/username
        - Extract GitHub URLs in format: https://github.com/username
        - For current positions/education, set is_current: true and omit end dates
        - If no activities found, return empty array
        - If no skills found, return empty array
        - Ensure all dates are reasonable (not in future, not too far in past)
      PROMPT
    end

    def api_endpoint
      ENV.fetch('DEEPSEEK_API_ENDPOINT', 'https://api.deepseek.com/v1/chat/completions')
    end

    def api_key
      ENV['DEEPSEEK_API_KEY'].tap do |key|
        raise "DEEPSEEK_API_KEY environment variable is not set" if key.blank?
      end
    end

    def model_name
      ENV.fetch('DEEPSEEK_MODEL', 'deepseek-chat')
    end
  end
end
