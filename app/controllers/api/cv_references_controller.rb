class Api::CvReferencesController < ApplicationController
  before_action :authenticate_user!, except: [:index, :info, :pdf]
  before_action :set_cv

  # GET /api/cvs/:cv_id/references
  def index
    render json: {
      success: true,
      has_references: @cv.has_any_references?,
      total_references: @cv.total_references_count,
      references_by_section: @cv.references_by_section,
      entries_with_references: @cv.entries_with_references.map do |entry|
        {
          id: entry.id,
          type: entry.class.name.underscore.gsub('cv_', '').gsub('_entry', ''),
          title: entry_title(entry),
          references_count: entry.references_count
        }
      end
    }
  end

  # GET /api/cvs/:cv_id/references/info
  def info
    render json: {
      success: true,
      has_references: @cv.has_any_references?,
      total_references: @cv.total_references_count,
      references_by_section: @cv.references_by_section,
      estimated_size_mb: estimate_total_size_mb
    }
  end

  # GET /api/cvs/:cv_id/references/pdf
  def pdf
    unless @cv.has_any_references?
      return render json: {
        success: false,
        message: 'This CV has no reference documents'
      }, status: :not_found
    end

    # This endpoint would generate a combined PDF of all references
    # For now, return reference information
    render json: {
      success: true,
      message: 'PDF generation not yet implemented',
      references: collect_all_references
    }
  end

  private

  def set_cv
    @cv = if user_signed_in?
      current_user.cvs.find(params[:cv_id])
    else
      Cv.find_by(id: params[:cv_id], user_id: nil)
    end

    unless @cv
      render json: {
        success: false,
        message: 'CV not found'
      }, status: :not_found
    end
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'CV not found'
    }, status: :not_found
  end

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

  def entry_title(entry)
    case entry
    when CvEducationEntry
      "#{entry.institution} - #{entry.program_name}"
    when CvExperienceEntry
      "#{entry.job_title} at #{entry.company}"
    when CvActivityEntry
      "#{entry.role} at #{entry.organization}"
    else
      entry.try(:title) || "Entry ##{entry.id}"
    end
  end

  def estimate_total_size_mb
    total_bytes = @cv.entries_with_references.sum do |entry|
      entry.reference_documents.sum(&:file_size_bytes)
    end
    (total_bytes / 1024.0 / 1024.0).round(2)
  end

  def collect_all_references
    references = []
    @cv.entries_with_references.each do |entry|
      entry.reference_documents.each do |ref_doc|
        references << {
          id: ref_doc.id,
          title: ref_doc.title,
          document_type: ref_doc.document_type,
          file_size_bytes: ref_doc.file_size_bytes,
          original_filename: ref_doc.original_filename,
          entry_type: entry.class.name.underscore.gsub('cv_', '').gsub('_entry', ''),
          entry_title: entry_title(entry)
        }
      end
    end
    references
  end
end