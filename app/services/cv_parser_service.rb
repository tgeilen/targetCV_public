class CvParserService
  class << self
    def parse_cv_upload(file, user)
      start_time = Time.current
      processing_metrics = {
        file_size: file.size,
        file_type: file.content_type,
        file_name: file.original_filename,
        user_id: user&.id
      }

      Rails.logger.info "Starting CV parsing for user #{user&.id}, file: #{file.original_filename}"

      begin
        # Step 1: Extract text using OCR
        ocr_result = MistralOcrService.extract_text_from_file(file)
        
        if ocr_result[:error]
          Rails.logger.error "OCR extraction failed: #{ocr_result[:error]}"
          return {
            success: false,
            error: "Failed to extract text from file: #{ocr_result[:error]}",
            processing_time: Time.current - start_time
          }
        end

        ocr_text = ocr_result[:text]
        Rails.logger.info "OCR extraction successful, extracted #{ocr_text.length} characters"

        # Step 2: Extract structured data using LLM
        llm_result = extract_cv_data_with_llm(ocr_text)
        
        if llm_result[:error]
          Rails.logger.error "LLM extraction failed: #{llm_result[:error]}"
          return {
            success: false,
            error: "Failed to extract CV data: #{llm_result[:error]}",
            processing_time: Time.current - start_time
          }
        end

        # Step 3: Transform LLM response to CV builder format
        transformed_data = DataTransformer.transform_to_cv_format(llm_result)
        
        # Step 4: Validate extracted data
        validation_result = DataTransformer.validate_cv_data(transformed_data)
        
        processing_time = Time.current - start_time
        processing_metrics[:processing_time_seconds] = processing_time
        processing_metrics[:success] = true

        Rails.logger.info "CV parsing completed successfully in #{processing_time.round(2)}s"

        {
          success: true,
          message: "CV parsed successfully",
          cv_data: transformed_data,
          metadata: {
            processing_time_seconds: processing_time.round(2),
            confidence_score: ocr_result[:confidence] || 0.8,
            ocr_text_length: ocr_text.length,
            validation_warnings: validation_result[:warnings]
          }
        }

      rescue => e
        processing_time = Time.current - start_time
        processing_metrics[:success] = false
        processing_metrics[:error] = e.message

        Rails.logger.error "CV parsing failed: #{e.message}"
        Rails.logger.error e.backtrace.join("\n")

        {
          success: false,
          error: "CV parsing failed: #{e.message}",
          processing_time: processing_time
        }
      ensure
        # Log processing metrics for analytics
        log_processing_metrics(processing_metrics)
      end
    end

    private

    def log_processing_metrics(metrics)
      Rails.logger.info "CV Parser Metrics: #{metrics.to_json}"
      
      # Could be extended to store in database for analytics
      # CvParsingMetric.create!(metrics)
    end

    # Choose LLM provider based on environment variable
    def extract_cv_data_with_llm(ocr_text)
      case ENV['MODEL_PROVIDER']&.downcase
      when 'google-gemini'
        Rails.logger.info "Using Google Gemini for CV extraction"
        GeminiApiService.extract_cv_data(ocr_text)
      when 'deepseek'
        Rails.logger.info "Using DeepSeek for CV extraction"
        DeepseekApiService.extract_cv_data(ocr_text)
      else
        # Default to DeepSeek for backward compatibility
        Rails.logger.info "No MODEL_PROVIDER specified, defaulting to DeepSeek"
        DeepseekApiService.extract_cv_data(ocr_text)
      end
    end

    # Data transformation and validation module
    class DataTransformer
      # Transform LLM response to match Cv#to_hash format
      def self.transform_to_cv_format(llm_data)
        # Handle both string and symbol keys, and nested cv_data structure
        data = llm_data.is_a?(Hash) ? llm_data : {}
        cv_data = data[:cv_data] || data['cv_data'] || data
        
        
        {
          personal_info: transform_personal_info(cv_data['personal_info'] || cv_data[:personal_info]),
          education_list: transform_education_list(cv_data['education_list'] || cv_data[:education_list]),
          experience_list: transform_experience_list(cv_data['experience_list'] || cv_data[:experience_list]),
          activities_list: transform_activities_list(cv_data['activities_list'] || cv_data[:activities_list]),
          skill_categories_list: transform_skill_categories(cv_data['skill_categories_list'] || cv_data[:skill_categories_list])
        }
      end

      def self.validate_cv_data(cv_data)
        errors = []
        warnings = []
        
        # Critical validations
        if cv_data[:personal_info][:full_name].blank?
          errors << "Missing personal information"
        end
        
        if cv_data[:education_list].empty?
          warnings << "No education entries found"
        end
        
        if cv_data[:experience_list].empty?
          warnings << "No experience entries found"
        end
        
        # Warnings for incomplete data
        if cv_data[:personal_info][:email].blank?
          warnings << "Email address missing"
        end
        
        if cv_data[:personal_info][:phone].blank?
          warnings << "Phone number missing"
        end

        # Validate date ranges
        validate_date_ranges(cv_data, warnings)
        
        { valid: errors.empty?, errors: errors, warnings: warnings }
      end

      private

      def self.transform_personal_info(data)
        return default_personal_info if data.blank?
        
        {
          full_name: sanitize_string(data['full_name']),
          email: sanitize_email(data['email']),
          phone: sanitize_phone(data['phone']),
          location: sanitize_string(data['location']),
          website: sanitize_url(data['website']),
          linkedin_url: sanitize_url(data['linkedin_url']),
          github_url: sanitize_url(data['github_url']),
          professional_summary: sanitize_string(data['professional_summary'])
        }
      end

      def self.transform_education_list(data)
        return [default_education_entry] if data.blank?
        
        data.map do |edu|
          {
            institution: sanitize_string(edu['institution']),
            location: sanitize_string(edu['location']),
            program_name: sanitize_string(edu['program_name']),
            program_type: sanitize_string(edu['program_type']),
            field_of_study: sanitize_string(edu['field_of_study']),
            gpa: sanitize_string(edu['gpa']),
            start_month: sanitize_month(edu['start_month']),
            start_year: sanitize_year(edu['start_year']),
            end_month: sanitize_month(edu['end_month']),
            end_year: sanitize_year(edu['end_year']),
            is_current: !!edu['is_current'],
            bullet_points: sanitize_bullet_points(edu['bullet_points'])
          }
        end
      end

      def self.transform_experience_list(data)
        return [default_experience_entry] if data.blank?
        
        data.map do |exp|
          {
            job_title: sanitize_string(exp['job_title']),
            company: sanitize_string(exp['company']),
            company_url: sanitize_url(exp['company_url']),
            location: sanitize_string(exp['location']),
            employment_type: sanitize_string(exp['employment_type']),
            company_description: sanitize_string(exp['company_description']),
            start_month: sanitize_month(exp['start_month']),
            start_year: sanitize_year(exp['start_year']),
            end_month: sanitize_month(exp['end_month']),
            end_year: sanitize_year(exp['end_year']),
            is_current: !!exp['is_current'],
            bullet_points: sanitize_bullet_points(exp['bullet_points']),
            highlighted_skills: sanitize_bullet_points(exp['highlighted_skills']),
            highlighted_projects: sanitize_bullet_points(exp['highlighted_projects'])
          }
        end
      end

      def self.transform_activities_list(data)
        return [default_activity_entry] if data.blank?
        
        data.map do |act|
          {
            organization: sanitize_string(act['organization']),
            role: sanitize_string(act['role']),
            location: sanitize_string(act['location']),
            activity_type: sanitize_string(act['activity_type']),
            url: sanitize_url(act['url']),
            start_month: sanitize_month(act['start_month']),
            start_year: sanitize_year(act['start_year']),
            end_month: sanitize_month(act['end_month']),
            end_year: sanitize_year(act['end_year']),
            is_current: !!act['is_current'],
            bullet_points: sanitize_bullet_points(act['bullet_points'])
          }
        end
      end

      def self.transform_skill_categories(data)
        return [default_skill_category] if data.blank?
        
        data.map do |skill|
          {
            category_name: sanitize_string(skill['category_name']),
            content: sanitize_string(skill['content'])
          }
        end
      end

      # Sanitization helpers
      def self.sanitize_string(value)
        return '' if value.nil?
        value.to_s.strip
      end

      def self.sanitize_email(value)
        email = sanitize_string(value)
        # Basic email validation
        email.match?(/\A[^@\s]+@[^@\s]+\z/) ? email : ''
      end

      def self.sanitize_phone(value)
        # Remove common phone formatting, keep numbers and basic chars
        sanitize_string(value).gsub(/[^\d\s\-\+\(\)]/, '')
      end

      def self.sanitize_url(value)
        return nil if value.nil? || value.to_s.strip.empty?
        url = sanitize_string(value)
        # Add https if missing protocol
        url.match?(/\Ahttps?:\/\//) ? url : "https://#{url}"
      end

      def self.sanitize_month(value)
        return nil if value.nil?
        month = value.to_i
        (1..12).include?(month) ? month : nil
      end

      def self.sanitize_year(value)
        return nil if value.nil?
        year = value.to_i
        # Reasonable year range for CVs
        (1950..Time.current.year + 10).include?(year) ? year : nil
      end

      def self.sanitize_bullet_points(value)
        return [''] if value.blank?
        
        points = value.is_a?(Array) ? value : [value]
        cleaned = points.map { |p| sanitize_string(p) }.reject(&:empty?)
        cleaned.empty? ? [''] : cleaned
      end

      def self.validate_date_ranges(cv_data, warnings)
        current_year = Time.current.year
        
        # Validate education dates
        cv_data[:education_list].each do |edu|
          if edu[:start_year] && edu[:start_year] > current_year
            warnings << "Education start year #{edu[:start_year]} is in the future"
          end
          if edu[:end_year] && edu[:end_year] > current_year && !edu[:is_current]
            warnings << "Education end year #{edu[:end_year]} is in the future"
          end
        end

        # Validate experience dates
        cv_data[:experience_list].each do |exp|
          if exp[:start_year] && exp[:start_year] > current_year
            warnings << "Experience start year #{exp[:start_year]} is in the future"
          end
          if exp[:end_year] && exp[:end_year] > current_year && !exp[:is_current]
            warnings << "Experience end year #{exp[:end_year]} is in the future"
          end
        end
      end

      # Defaults matching frontend expectations
      def self.default_personal_info
        { 
          full_name: '', email: '', phone: '', location: '', 
          website: nil, linkedin_url: nil, github_url: nil, professional_summary: nil
        }
      end

      def self.default_education_entry
        {
          institution: '', location: '', program_name: '', program_type: '',
          field_of_study: nil, gpa: '', start_month: nil, start_year: nil, 
          end_month: nil, end_year: nil, is_current: false, bullet_points: ['']
        }
      end

      def self.default_experience_entry
        {
          job_title: '', company: '', company_url: nil, location: '', 
          employment_type: nil, company_description: nil, start_month: nil, 
          start_year: nil, end_month: nil, end_year: nil, is_current: false, 
          bullet_points: [''], highlighted_skills: [], highlighted_projects: []
        }
      end

      def self.default_activity_entry
        {
          organization: '', role: '', location: nil, activity_type: nil, 
          url: nil, start_month: nil, start_year: nil, end_month: nil, 
          end_year: nil, is_current: false, bullet_points: ['']
        }
      end

      def self.default_skill_category
        { category_name: '', content: '' }
      end
    end
  end
end
