class Api::CvExperienceEntriesController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :set_cv
  before_action :set_cv_experience_entry, only: [:show, :update, :destroy]

  # GET /api/cvs/:cv_id/experience_entries
  def index
    @cv_experience_entries = @cv.cv_experience_entries.order(:sort_order)
    
    render json: {
      success: true,
      cv_experience_entries: @cv_experience_entries.map { |entry| experience_entry_response(entry) }
    }
  end

  # GET /api/cvs/:cv_id/experience_entries/:id
  def show
    render json: {
      success: true,
      cv_experience_entry: experience_entry_response(@cv_experience_entry)
    }
  end

  # POST /api/cvs/:cv_id/experience_entries
  def create
    @cv_experience_entry = @cv.cv_experience_entries.build(cv_experience_entry_params)
    @cv_experience_entry.sort_order = @cv.cv_experience_entries.maximum(:sort_order).to_i + 1

    if @cv_experience_entry.save
      render json: {
        success: true,
        message: 'Experience entry created successfully',
        cv_experience_entry: experience_entry_response(@cv_experience_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create experience entry',
        errors: @cv_experience_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # POST /api/cvs/:cv_id/experience_entries/from_master/:master_experience_entry_id
  def create_from_master
    master_experience = current_user.master_experience_entries.find(params[:master_experience_entry_id])
    @cv_experience_entry = @cv.cv_experience_entries.build(
      master_experience.to_cv_entry_attributes(cv_experience_entry_params)
    )
    @cv_experience_entry.sort_order = @cv.cv_experience_entries.maximum(:sort_order).to_i + 1
    @cv_experience_entry.master_experience_entry = master_experience

    if @cv_experience_entry.save
      render json: {
        success: true,
        message: 'Experience entry created from master successfully',
        cv_experience_entry: experience_entry_response(@cv_experience_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create experience entry from master',
        errors: @cv_experience_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/cvs/:cv_id/experience_entries/:id
  def update
    if @cv_experience_entry.update(cv_experience_entry_params)
      render json: {
        success: true,
        message: 'Experience entry updated successfully',
        cv_experience_entry: experience_entry_response(@cv_experience_entry)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update experience entry',
        errors: @cv_experience_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/cvs/:cv_id/experience_entries/:id
  def destroy
    @cv_experience_entry.destroy
    
    render json: {
      success: true,
      message: 'Experience entry deleted successfully'
    }
  end

  # PATCH /api/cvs/:cv_id/experience_entries/reorder
  def reorder
    ActiveRecord::Base.transaction do
      params[:order].each do |order_params|
        @cv.cv_experience_entries.find(order_params[:id]).update!(sort_order: order_params[:sort_order])
      end
    end

    render json: {
      success: true,
      message: 'Experience entries reordered successfully'
    }
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound => e
    render json: {
      success: false,
      message: 'Failed to reorder experience entries',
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

  def set_cv_experience_entry
    @cv_experience_entry = @cv.cv_experience_entries.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Experience entry not found'
    }, status: :not_found
  end

  def cv_experience_entry_params
    params.require(:cv_experience_entry).permit(
      :company,
      :job_title,
      :start_date,
      :end_date,
      :is_current,
      :location,
      :employment_type,
      :company_description,
      :technologies_used,
      :key_achievements,
      bullet_points: []
    )
  end

  def experience_entry_response(entry)
    {
      id: entry.id,
      company: entry.company,
      job_title: entry.job_title,
      start_date: entry.start_date,
      end_date: entry.end_date,
      is_current: entry.is_current,
      location: entry.location,
      employment_type: entry.employment_type,
      company_description: entry.company_description,
      technologies_used: entry.technologies_used,
      key_achievements: entry.key_achievements,
      bullet_points: entry.bullet_points,
      sort_order: entry.sort_order,
      master_experience_entry_id: entry.master_experience_entry_id,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end
end 