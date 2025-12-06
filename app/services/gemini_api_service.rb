class GeminiApiService
  require 'net/http'
  require 'json'
  require 'uri'
  require_relative 'prompts/cv_extraction_prompt'

  class << self
    def extract_cv_data(ocr_text)
      return { error: 'OCR text is empty' } if ocr_text.blank?

      begin
        response = make_api_request(ocr_text)
        parse_response(response)
      rescue => e
        Rails.logger.error "Gemini API error: #{e.message}"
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
      request['x-goog-api-key'] = api_key
      request['Content-Type'] = 'application/json'
      request.body = build_request_body(ocr_text)

      Rails.logger.info "Making Gemini API request for CV extraction"
      response = http.request(request)
      
      Rails.logger.info "Gemini API response status: #{response.code}"
      
      unless response.code == '200'
        raise "API request failed with status #{response.code}: #{response.body}"
      end

      JSON.parse(response.body)
    rescue Timeout::Error => e
      Rails.logger.error "Gemini API timeout: #{e.message}"
      raise "Request timed out. Please try again with a smaller file."
    rescue JSON::ParserError => e
      Rails.logger.error "Gemini API JSON parse error: #{e.message}"
      raise "Invalid response from AI service. Please try again."
    end

    def build_request_body(ocr_text)
      {
        contents: [
          {
            parts: [
              {
                text: Prompts::CvExtractionPrompt.system_prompt + "\n\n" + Prompts::CvExtractionPrompt.user_prompt(ocr_text)
              }
            ]
          }
        ],
        generationConfig: {
          responseMimeType: "application/json",
          responseSchema: cv_schema,
          temperature: 0.1,
          maxOutputTokens: 4000
        }
      }.to_json
    end

    def parse_response(response)
      Rails.logger.info "Gemini API raw response: #{response.inspect}"
      
      content = response.dig('candidates', 0, 'content', 'parts', 0, 'text')
      Rails.logger.info "Extracted content from Gemini: #{content}"
      
      if content.blank?
        Rails.logger.error "Empty response from Gemini API"
        Rails.logger.error "Full response structure: #{response.keys}"
        return { error: "No data extracted from CV" }
      end

      # Parse the JSON response from the LLM
      begin
        extracted_data = JSON.parse(content)
        Rails.logger.info "Successfully extracted CV data from Gemini API"
        Rails.logger.info "Parsed data: #{extracted_data.inspect}"
        { cv_data: extracted_data }
      rescue JSON::ParserError => e
        Rails.logger.error "Failed to parse LLM response as JSON: #{e.message}"
        Rails.logger.error "Raw response: #{content}"
        { error: "Failed to parse extracted data. Please try again." }
      end
    end

    def cv_schema
      {
        type: "OBJECT",
        properties: {
          personal_info: {
            type: "OBJECT",
            properties: {
              full_name: { type: "STRING" },
              email: { type: "STRING" },
              phone: { type: "STRING" },
              location: { type: "STRING" },
              website: { type: "STRING" },
              linkedin_url: { type: "STRING" },
              github_url: { type: "STRING" },
              professional_summary: { type: "STRING" }
            },
            propertyOrdering: ["full_name", "email", "phone", "location", "website", "linkedin_url", "github_url", "professional_summary"]
          },
          education_list: {
            type: "ARRAY",
            items: {
              type: "OBJECT",
              properties: {
                institution: { type: "STRING" },
                location: { type: "STRING" },
                program_name: { type: "STRING" },
                program_type: { type: "STRING" },
                field_of_study: { type: "STRING" },
                gpa: { type: "STRING" },
                start_month: { type: "INTEGER" },
                start_year: { type: "INTEGER" },
                end_month: { type: "INTEGER" },
                end_year: { type: "INTEGER" },
                is_current: { type: "BOOLEAN" },
                bullet_points: {
                  type: "ARRAY",
                  items: { type: "STRING" }
                }
              },
              propertyOrdering: ["institution", "location", "program_name", "program_type", "field_of_study", "gpa", "start_month", "start_year", "end_month", "end_year", "is_current", "bullet_points"]
            }
          },
          experience_list: {
            type: "ARRAY",
            items: {
              type: "OBJECT",
              properties: {
                job_title: { type: "STRING" },
                company: { type: "STRING" },
                company_url: { type: "STRING" },
                location: { type: "STRING" },
                employment_type: { type: "STRING" },
                company_description: { type: "STRING" },
                start_month: { type: "INTEGER" },
                start_year: { type: "INTEGER" },
                end_month: { type: "INTEGER" },
                end_year: { type: "INTEGER" },
                is_current: { type: "BOOLEAN" },
                bullet_points: {
                  type: "ARRAY",
                  items: { type: "STRING" }
                },
                highlighted_skills: {
                  type: "ARRAY",
                  items: { type: "STRING" }
                },
                highlighted_projects: {
                  type: "ARRAY",
                  items: { type: "STRING" }
                }
              },
              propertyOrdering: ["job_title", "company", "company_url", "location", "employment_type", "company_description", "start_month", "start_year", "end_month", "end_year", "is_current", "bullet_points", "highlighted_skills", "highlighted_projects"]
            }
          },
          activities_list: {
            type: "ARRAY",
            items: {
              type: "OBJECT",
              properties: {
                organization: { type: "STRING" },
                role: { type: "STRING" },
                location: { type: "STRING" },
                activity_type: { type: "STRING" },
                url: { type: "STRING" },
                start_month: { type: "INTEGER" },
                start_year: { type: "INTEGER" },
                end_month: { type: "INTEGER" },
                end_year: { type: "INTEGER" },
                is_current: { type: "BOOLEAN" },
                bullet_points: {
                  type: "ARRAY",
                  items: { type: "STRING" }
                }
              },
              propertyOrdering: ["organization", "role", "location", "activity_type", "url", "start_month", "start_year", "end_month", "end_year", "is_current", "bullet_points"]
            }
          },
          skill_categories_list: {
            type: "ARRAY",
            items: {
              type: "OBJECT",
              properties: {
                category_name: { type: "STRING" },
                content: { type: "STRING" }
              },
              propertyOrdering: ["category_name", "content"]
            }
          }
        },
        propertyOrdering: ["personal_info", "education_list", "experience_list", "activities_list", "skill_categories_list"]
      }
    end

    def api_key
      ENV['GEMINI_API_KEY'].tap do |key|
        raise "GEMINI_API_KEY environment variable is not set" if key.blank?
      end
    end

    def api_endpoint
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent"
    end
  end
end
