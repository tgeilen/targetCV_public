class Api::CvParser::CvParserController < ApplicationController
  skip_before_action :authenticate_user!
  protect_from_forgery with: :null_session # For API requests
  before_action :set_default_response_format
  before_action :authenticate_user_session, only: [:upload]
  before_action :validate_file_presence, only: [:upload]

  def upload
    begin
      # Validate file size and type
      validation_result = validate_file_params
      unless validation_result[:valid]
        return render json: {
          success: false,
          message: validation_result[:message],
          errors: validation_result[:errors]
        }, status: validation_result[:status]
      end

      # Process the CV upload
      result = CvParserService.parse_cv_upload(params[:file], current_user)
      
      if result[:success]
        render json: {
          success: true,
          message: result[:message],
          cv_data: result[:cv_data],
          metadata: result[:metadata]
        }
      else
        render json: {
          success: false,
          message: 'CV parsing failed',
          error: result[:error],
          processing_time: result[:processing_time]
        }, status: :unprocessable_entity
      end

    rescue => e
      Rails.logger.error "CV Parser Controller error: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'An unexpected error occurred',
        error: 'Internal server error'
      }, status: :internal_server_error
    end
  end

  private

  def set_default_response_format
    request.format = :json
  end

  def authenticate_user_session
    user_id = session[:user_id] || cookies.signed[:remember_user_token]
    
    unless user_id && (current_user = User.find_by(id: user_id))
      render json: { success: false, message: 'Not signed in' }, status: :unauthorized
      return
    end
    
    @current_user = current_user
  end

  def current_user
    @current_user
  end

  def validate_file_presence
    unless params[:file].present?
      render json: {
        success: false,
        message: 'No file provided',
        errors: ['File is required']
      }, status: :bad_request
    end
  end

  def validate_file_params
    file = params[:file]
    
    # Check file size (10MB limit)
    if file.size > 10.megabytes
      return {
        valid: false,
        message: 'File too large',
        errors: ['File size exceeds 10MB limit'],
        status: :payload_too_large
      }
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
      return {
        valid: false,
        message: 'Unsupported file type',
        errors: ['Only PDF, Word documents, images, and text files are supported'],
        status: :unsupported_media_type
      }
    end

    # Check file extension as additional validation
    allowed_extensions = %w[.pdf .doc .docx .jpg .jpeg .png .gif .txt]
    file_extension = File.extname(file.original_filename).downcase
    
    unless allowed_extensions.include?(file_extension)
      return {
        valid: false,
        message: 'Unsupported file format',
        errors: ['File extension not supported'],
        status: :unsupported_media_type
      }
    end

    # Check for empty file
    if file.size == 0
      return {
        valid: false,
        message: 'Empty file',
        errors: ['File is empty'],
        status: :bad_request
      }
    end

    { valid: true }
  end
end
