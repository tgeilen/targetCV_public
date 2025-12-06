class Api::CvEducationEntriesController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :set_cv
  before_action :set_cv_education_entry, only: [:show, :update, :destroy]

  # GET /api/cvs/:cv_id/education_entries
  def index
    @cv_education_entries = @cv.cv_education_entries.order(:sort_order)
    
    render json: {
      success: true,
      cv_education_entries: @cv_education_entries.map { |entry| education_entry_response(entry) }
    }
  end

  # GET /api/cvs/:cv_id/education_entries/:id
  def show
    render json: {
      success: true,
      cv_education_entry: education_entry_response(@cv_education_entry)
    }
  end

  # POST /api/cvs/:cv_id/education_entries
  def create
    @cv_education_entry = @cv.cv_education_entries.build(cv_education_entry_params)
    @cv_education_entry.sort_order = @cv.cv_education_entries.maximum(:sort_order).to_i + 1

    if @cv_education_entry.save
      render json: {
        success: true,
        message: 'Education entry created successfully',
        cv_education_entry: education_entry_response(@cv_education_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create education entry',
        errors: @cv_education_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # POST /api/cvs/:cv_id/education_entries/from_master/:master_education_entry_id
  def create_from_master
    master_education = current_user.master_education_entries.find(params[:master_education_entry_id])
    @cv_education_entry = @cv.cv_education_entries.build(
      master_education.to_cv_entry_attributes(cv_education_entry_params)
    )
    @cv_education_entry.sort_order = @cv.cv_education_entries.maximum(:sort_order).to_i + 1
    @cv_education_entry.master_education_entry = master_education

    if @cv_education_entry.save
      render json: {
        success: true,
        message: 'Education entry created from master successfully',
        cv_education_entry: education_entry_response(@cv_education_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create education entry from master',
        errors: @cv_education_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/cvs/:cv_id/education_entries/:id
  def update
    if @cv_education_entry.update(cv_education_entry_params)
      render json: {
        success: true,
        message: 'Education entry updated successfully',
        cv_education_entry: education_entry_response(@cv_education_entry)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update education entry',
        errors: @cv_education_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/cvs/:cv_id/education_entries/:id
  def destroy
    @cv_education_entry.destroy
    
    render json: {
      success: true,
      message: 'Education entry deleted successfully'
    }
  end

  # PATCH /api/cvs/:cv_id/education_entries/reorder
  def reorder
    ActiveRecord::Base.transaction do
      params[:order].each do |order_params|
        @cv.cv_education_entries.find(order_params[:id]).update!(sort_order: order_params[:sort_order])
      end
    end

    render json: {
      success: true,
      message: 'Education entries reordered successfully'
    }
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound => e
    render json: {
      success: false,
      message: 'Failed to reorder education entries',
      error: e.message
    }, status: :unprocessable_entity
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

  def set_cv_education_entry
    @cv_education_entry = @cv.cv_education_entries.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Education entry not found'
    }, status: :not_found
  end

  def cv_education_entry_params
    params.require(:cv_education_entry).permit(
      :institution,
      :location,
      :start_date,
      :end_date,
      :is_current,
      :program_name,
      :program_type,
      :field_of_study,
      :gpa,
      :honors,
      bullet_points: []
    )
  end

  def education_entry_response(entry)
    {
      id: entry.id,
      institution: entry.institution,
      location: entry.location,
      start_date: entry.start_date,
      end_date: entry.end_date,
      is_current: entry.is_current,
      program_name: entry.program_name,
      program_type: entry.program_type,
      field_of_study: entry.field_of_study,
      gpa: entry.gpa,
      honors: entry.honors,
      bullet_points: entry.bullet_points,
      sort_order: entry.sort_order,
      master_education_entry_id: entry.master_education_entry_id,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end
end 