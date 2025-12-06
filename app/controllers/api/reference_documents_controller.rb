class Api::ReferenceDocumentsController < ApplicationController
  # Override the ApplicationController's authentication with our custom one
  before_action :authenticate_user!, except: []
  before_action :set_documentable
  before_action :set_reference_document, only: [:show, :update, :destroy, :download]
  
  # GET /api/master_experience_entries/:id/reference_documents
  # GET /api/cvs/:cv_id/experience_entries/:id/reference_documents
  def index
    @reference_documents = @documentable.reference_documents.ordered
    render json: { 
      success: true, 
      reference_documents: @reference_documents.map { |doc| document_response(doc) }
    }
  end

  # GET /api/master_experience_entries/:id/reference_documents/:id
  def show
    render json: {
      success: true,
      reference_document: document_response(@reference_document)
    }
  end
  
  # POST /api/master_experience_entries/:id/reference_documents
  def create
    # Handle multiple files from frontend (sent as reference_documents[])
    files = params[:reference_documents] || []
    
    if files.empty?
      return render json: {
        success: false,
        message: 'No files provided'
      }, status: :bad_request
    end

    uploaded_documents = []
    errors = []

    files.each do |file|
      # Validate file size (10MB limit)
      if file.size > 10.megabytes
        errors << "#{file.original_filename}: File size too large. Maximum size is 10MB."
        next
      end

      # Validate file type
      allowed_types = %w[
        application/pdf
        application/msword
        application/vnd.openxmlformats-officedocument.wordprocessingml.document
        image/jpeg
        image/png
        image/gif
        text/plain
      ]
      
      unless allowed_types.include?(file.content_type)
        errors << "#{file.original_filename}: Invalid file type. Only PDF, Word documents, images, and text files are allowed."
        next
      end

      begin
        ActiveRecord::Base.transaction do
          # Upload to Azure
          blob_key = AzureBlobService.upload(
            file, 
            file.original_filename
          )
          
          # Create reference document record
          reference_document = @documentable.reference_documents.build(
            title: file.original_filename.split('.').first.humanize,
            description: "Uploaded document",
            document_type: determine_document_type(file.content_type)
          )
          
          reference_document.assign_attributes(
            azure_blob_key: blob_key,
            azure_container: ENV.fetch('AZURE_STORAGE_CONTAINER', 'cv-references'),
            original_filename: file.original_filename,
            content_type: file.content_type,
            file_size_bytes: file.size,
            sort_order: @documentable.reference_documents.maximum(:sort_order).to_i + uploaded_documents.length + 1
          )
          
          if reference_document.save
            uploaded_documents << reference_document
          else
            # Clean up blob if model save fails
            AzureBlobService.delete(blob_key)
            errors << "#{file.original_filename}: #{reference_document.errors.full_messages.join(', ')}"
          end
        end
      rescue => e
        Rails.logger.error "Reference document upload failed for #{file.original_filename}: #{e.message}"
        errors << "#{file.original_filename}: Upload failed"
      end
    end

    if uploaded_documents.any?
      # Update parent entry's has_references flag
      @documentable.update_column(:has_references, true)
      
      if errors.any?
        render json: {
          success: true,
          message: "#{uploaded_documents.length} file(s) uploaded successfully. #{errors.length} file(s) failed.",
          reference_documents: uploaded_documents.map { |doc| document_response(doc) },
          errors: errors
        }, status: :created
      else
        render json: {
          success: true,
          message: "#{uploaded_documents.length} file(s) uploaded successfully",
          reference_documents: uploaded_documents.map { |doc| document_response(doc) }
        }, status: :created
      end
    else
      render json: {
        success: false,
        message: 'All uploads failed',
        errors: errors
      }, status: :unprocessable_entity
    end
  end

  # PATCH /api/master_experience_entries/:id/reference_documents/:id
  def update
    if @reference_document.update(reference_document_params.except(:file))
      render json: {
        success: true,
        message: 'Reference document updated successfully',
        reference_document: document_response(@reference_document)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update reference document',
        errors: @reference_document.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/master_experience_entries/:id/reference_documents/:id
  def destroy
    begin
      @reference_document.destroy!
      
      # Update parent entry's has_references flag if no more references
      unless @documentable.reference_documents.exists?
        @documentable.update_column(:has_references, false)
      end
      
      render json: {
        success: true,
        message: 'Reference document deleted successfully'
      }
    rescue => e
      Rails.logger.error "Failed to delete reference document: #{e.message}"
      render json: {
        success: false,
        message: 'Failed to delete reference document'
      }, status: :internal_server_error
    end
  end

  # GET /api/master_experience_entries/:id/reference_documents/:id/download
  def download
    begin
      # Get the Azure blob content directly
      blob_content = AzureBlobService.download_content(@reference_document.azure_blob_key, @reference_document.azure_container)
      
      # Set appropriate headers for file download
      response.headers['Content-Type'] = @reference_document.content_type || 'application/octet-stream'
      response.headers['Content-Disposition'] = "attachment; filename=\"#{@reference_document.original_filename}\""
      response.headers['Content-Length'] = @reference_document.file_size_bytes.to_s
      response.headers['Cache-Control'] = 'private, no-cache'
      
      # Stream the binary content
      render body: blob_content
    rescue => e
      Rails.logger.error "Failed to download reference document: #{e.message}"
      render json: {
        success: false,
        message: 'Failed to download document'
      }, status: :internal_server_error
    end
  end

  # POST /api/master_experience_entries/:id/reference_documents/reorder
  def reorder
    return render json: { success: false, message: 'No order provided' }, status: :bad_request unless params[:order].present?

    begin
      ActiveRecord::Base.transaction do
        params[:order].each_with_index do |id, index|
          @documentable.reference_documents.find(id).update!(sort_order: index)
        end
      end

      render json: { success: true, message: 'Reference documents reordered successfully' }
    rescue ActiveRecord::RecordNotFound
      render json: { success: false, message: 'Reference document not found' }, status: :not_found
    rescue => e
      Rails.logger.error "Failed to reorder reference documents: #{e.message}"
      render json: { success: false, message: 'Failed to reorder reference documents' }, status: :internal_server_error
    end
  end

  private

  def set_documentable
    # Support both master and CV entries for all three types
    if params[:master_experience_entry_id]
      @documentable = current_user.master_experience_entries.find(params[:master_experience_entry_id])
    elsif params[:master_education_entry_id]
      @documentable = current_user.master_education_entries.find(params[:master_education_entry_id])
    elsif params[:master_activity_id]
      @documentable = current_user.master_activities.find(params[:master_activity_id])
    elsif params[:cv_id] && params[:experience_entry_id]
      cv = current_user.cvs.find(params[:cv_id])
      @documentable = cv.cv_experience_entries.find(params[:experience_entry_id])
    elsif params[:cv_id] && params[:education_entry_id]
      cv = current_user.cvs.find(params[:cv_id])
      @documentable = cv.cv_education_entries.find(params[:education_entry_id])
    elsif params[:cv_id] && params[:activity_entry_id]
      cv = current_user.cvs.find(params[:cv_id])
      @documentable = cv.cv_activity_entries.find(params[:activity_entry_id])
    else
      render json: {
        success: false,
        message: 'Invalid entry type or missing parameters'
      }, status: :bad_request
    end
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Entry not found'
    }, status: :not_found
  end

  def set_reference_document
    @reference_document = @documentable.reference_documents.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Reference document not found'
    }, status: :not_found
  end

  def reference_document_params
    params.require(:reference_document).permit(:title, :description, :document_type)
  end

  def document_response(doc)
    {
      id: doc.id,
      title: doc.title,
      description: doc.description,
      document_type: doc.document_type,
      document_type_human: doc.document_type_human,
      original_filename: doc.original_filename,
      content_type: doc.content_type,
      file_size_bytes: doc.file_size_bytes,
      file_size_human: doc.file_size_human,
      sort_order: doc.sort_order,
      is_verified: doc.is_verified,
      is_image: doc.is_image?,
      is_pdf: doc.is_pdf?,
      is_document: doc.is_document?,
      created_at: doc.created_at,
      updated_at: doc.updated_at
    }
  end

  # Custom authentication for API - matches the pattern used in CvsController
  def user_signed_in?
    session[:user_id].present? || cookies.signed[:remember_user_token].present?
  end

  def current_user
    @current_user ||= begin
      user_id = session[:user_id] || cookies.signed[:remember_user_token]
      User.find_by(id: user_id) if user_id
    end
  end

  def authenticate_user!
    unless user_signed_in?
      render json: {
        success: false,
        message: 'Authentication required'
      }, status: :unauthorized
    end
  end

  def determine_document_type(content_type)
    case content_type
    when 'application/pdf'
      'certificate'
    when 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
      'letter'
    when /^image\//
      'portfolio'
    else
      'other'
    end
  end
end