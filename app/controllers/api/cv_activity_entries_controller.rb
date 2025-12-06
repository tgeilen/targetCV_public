class Api::CvActivityEntriesController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :set_cv
  before_action :set_cv_activity_entry, only: [:show, :update, :destroy]

  # GET /api/cvs/:cv_id/activity_entries
  def index
    @cv_activity_entries = @cv.cv_activity_entries.order(:sort_order)
    
    render json: {
      success: true,
      cv_activity_entries: @cv_activity_entries.map { |entry| activity_entry_response(entry) }
    }
  end

  # GET /api/cvs/:cv_id/activity_entries/:id
  def show
    render json: {
      success: true,
      cv_activity_entry: activity_entry_response(@cv_activity_entry)
    }
  end

  # POST /api/cvs/:cv_id/activity_entries
  def create
    @cv_activity_entry = @cv.cv_activity_entries.build(cv_activity_entry_params)
    @cv_activity_entry.sort_order = @cv.cv_activity_entries.maximum(:sort_order).to_i + 1

    if @cv_activity_entry.save
      render json: {
        success: true,
        message: 'Activity entry created successfully',
        cv_activity_entry: activity_entry_response(@cv_activity_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create activity entry',
        errors: @cv_activity_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # POST /api/cvs/:cv_id/activity_entries/from_master/:master_activity_id
  def create_from_master
    master_activity = current_user.master_activities.find(params[:master_activity_id])
    @cv_activity_entry = @cv.cv_activity_entries.build(
      master_activity.to_cv_entry_attributes(cv_activity_entry_params)
    )
    @cv_activity_entry.sort_order = @cv.cv_activity_entries.maximum(:sort_order).to_i + 1
    @cv_activity_entry.master_activity = master_activity

    if @cv_activity_entry.save
      render json: {
        success: true,
        message: 'Activity entry created from master successfully',
        cv_activity_entry: activity_entry_response(@cv_activity_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create activity entry from master',
        errors: @cv_activity_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/cvs/:cv_id/activity_entries/:id
  def update
    if @cv_activity_entry.update(cv_activity_entry_params)
      render json: {
        success: true,
        message: 'Activity entry updated successfully',
        cv_activity_entry: activity_entry_response(@cv_activity_entry)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update activity entry',
        errors: @cv_activity_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/cvs/:cv_id/activity_entries/:id
  def destroy
    @cv_activity_entry.destroy
    
    render json: {
      success: true,
      message: 'Activity entry deleted successfully'
    }
  end

  # PATCH /api/cvs/:cv_id/activity_entries/reorder
  def reorder
    ActiveRecord::Base.transaction do
      params[:order].each do |order_params|
        @cv.cv_activity_entries.find(order_params[:id]).update!(sort_order: order_params[:sort_order])
      end
    end

    render json: {
      success: true,
      message: 'Activity entries reordered successfully'
    }
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound => e
    render json: {
      success: false,
      message: 'Failed to reorder activity entries',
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

  def set_cv_activity_entry
    @cv_activity_entry = @cv.cv_activity_entries.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Activity entry not found'
    }, status: :not_found
  end

  def cv_activity_entry_params
    params.require(:cv_activity_entry).permit(
      :organization,
      :role,
      :start_date,
      :end_date,
      :is_current,
      :location,
      :description,
      :category,
      bullet_points: []
    )
  end

  def activity_entry_response(entry)
    {
      id: entry.id,
      organization: entry.organization,
      role: entry.role,
      start_date: entry.start_date,
      end_date: entry.end_date,
      is_current: entry.is_current,
      location: entry.location,
      description: entry.description,
      category: entry.category,
      bullet_points: entry.bullet_points,
      sort_order: entry.sort_order,
      master_activity_id: entry.master_activity_id,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end
end 