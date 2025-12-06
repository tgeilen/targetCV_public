class Api::CvExportsController < ApplicationController
  before_action :authenticated_user_required
  before_action :set_cv
  before_action :set_cv_export, only: [:show, :download, :download_with_references]

  # GET /api/cvs/:cv_id/exports
  def index
    @cv_exports = @cv.cv_exports.order(created_at: :desc)
    
    render json: {
      success: true,
      cv_exports: @cv_exports.map { |export| export_response(export) }
    }
  end

  # GET /api/cvs/:cv_id/exports/:id
  def show
    render json: {
      success: true,
      cv_export: export_response(@cv_export)
    }
  end

  # POST /api/cvs/:cv_id/exports
  def create
    @cv_export = @cv.cv_exports.build(cv_export_params)
    @cv_export.user = current_user
    @cv_export.ip_address = request.remote_ip
    @cv_export.user_agent = request.user_agent

    if @cv_export.save
      # Update references count and size for tracking
      update_export_references_metadata
      
      # Trigger background job for export generation
      CvExportWithReferencesJob.perform_later(@cv_export.id)
      
      render json: {
        success: true,
        message: 'Export request created successfully',
        cv_export: export_response(@cv_export)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create export request',
        errors: @cv_export.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # GET /api/cvs/:cv_id/exports/:id/download
  def download
    if @cv_export.completed?
      if @cv_export.file.attached?
        # Generate a temporary URL for the file
        url = Rails.application.routes.url_helpers.rails_blob_path(
          @cv_export.file,
          only_path: true
        )
        
        render json: {
          success: true,
          download_url: url,
          filename: @cv_export.file_name || "#{@cv.title.parameterize}.pdf",
          includes_references: @cv_export.include_references?,
          references_count: @cv_export.references_count || 0
        }
      else
        render json: {
          success: false,
          message: 'Export file not found'
        }, status: :not_found
      end
    else
      render json: {
        success: false,
        message: 'Export is not ready for download',
        status: @cv_export.status
      }, status: :unprocessable_entity
    end
  end

  # GET /api/cvs/:cv_id/exports/:id/download_with_references
  def download_with_references
    unless @cv.has_any_references?
      return render json: {
        success: false,
        message: 'This CV has no reference documents to include'
      }, status: :unprocessable_entity
    end

    # Create a new export specifically for references if one doesn't exist
    if @cv_export.include_references?
      download
    else
      # Create a new export with references included
      new_export = @cv.cv_exports.create!(
        export_format: @cv_export.export_format || 'pdf',
        include_references: true,
        user: current_user,
        ip_address: request.remote_ip,
        user_agent: request.user_agent,
        file_name: "#{@cv.title.parameterize}_with_references.pdf"
      )
      
      update_export_references_metadata(new_export)
      CvExportWithReferencesJob.perform_later(new_export.id)
      
      render json: {
        success: true,
        message: 'Export with references is being generated',
        cv_export: export_response(new_export)
      }, status: :accepted
    end
  end

  # GET /api/cvs/:cv_id/export_preview
  def preview
    render json: {
      success: true,
      cv: @cv.to_hash,
      has_references: @cv.has_any_references?,
      total_references: @cv.total_references_count,
      references_by_section: @cv.references_by_section,
      estimated_pages: estimate_pdf_pages
    }
  end

  private

  def set_cv
    @cv = current_user.cvs.find(params[:cv_id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'CV not found'
    }, status: :not_found
  end

  def set_cv_export
    @cv_export = @cv.cv_exports.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Export not found'
    }, status: :not_found
  end

  def cv_export_params
    params.require(:cv_export).permit(
      :export_format,
      :template_used,
      :include_references,
      :target_role,
      :target_company,
      :file_name
    )
  end

  def update_export_references_metadata(export = @cv_export)
    if export.include_references? && @cv.has_any_references?
      export.update!(
        references_count: @cv.total_references_count,
        references_package_size_bytes: estimate_references_size
      )
    end
  end

  def estimate_references_size
    total_size = 0
    @cv.entries_with_references.each do |entry|
      entry.reference_documents.each do |ref_doc|
        total_size += ref_doc.file_size_bytes || 0
      end
    end
    total_size
  end

  def estimate_pdf_pages
    # Base CV pages (rough estimate)
    base_pages = 1
    base_pages += 1 if @cv.cv_experience_entries.count > 3
    base_pages += 1 if @cv.cv_education_entries.count > 2
    
    # Reference pages (estimate)
    if @cv.has_any_references?
      reference_pages = 1 # Separator page
      reference_pages += @cv.references_by_section.values.sum # Rough estimate for documents
      reference_pages += @cv.entries_with_references.count # Entry header pages
      
      base_pages + reference_pages
    else
      base_pages
    end
  end

  def export_response(export)
    {
      id: export.id,
      export_format: export.export_format,
      status: export.status || 'pending',
      template_used: export.template_used,
      include_references: export.include_references?,
      references_count: export.references_count || 0,
      references_package_size_bytes: export.references_package_size_bytes,
      target_role: export.target_role,
      target_company: export.target_company,
      file_name: export.file_name,
      file_size_bytes: export.file_size_bytes,
      ip_address: export.ip_address,
      user_agent: export.user_agent,
      completed_at: export.completed_at,
      created_at: export.created_at,
      updated_at: export.updated_at,
      has_file: defined?(export.file) && export.respond_to?(:file) && export.file&.attached?
    }
  end
end