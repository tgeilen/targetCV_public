class Api::MasterActivitiesController < ApplicationController
  before_action :authenticated_user_required
  before_action :set_master_activity, only: [:show, :update, :destroy]
  
  # GET /api/master_activities
  def index
    @master_activities = current_user.master_activities
                                   .active
                                   .order(start_date: :desc)
    
    render json: {
      success: true,
      master_activities: @master_activities.map { |activity| activity_response(activity) }
    }
  end

  # GET /api/master_activities/:id
  def show
    render json: {
      success: true,
      master_activity: activity_response(@master_activity)
    }
  end

  # POST /api/master_activities
  def create
    @master_activity = current_user.master_activities.build(master_activity_params)

    if @master_activity.save
      render json: {
        success: true,
        message: 'Activity created successfully',
        master_activity: activity_response(@master_activity)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create activity',
        errors: @master_activity.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/master_activities/:id
  def update
    if @master_activity.update(master_activity_params)
      render json: {
        success: true,
        message: 'Activity updated successfully',
        master_activity: activity_response(@master_activity)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update activity',
        errors: @master_activity.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/master_activities/:id
  def destroy
    @master_activity.update(is_archived: true)
    
    render json: {
      success: true,
      message: 'Activity archived successfully'
    }
  end

  private

  def set_master_activity
    @master_activity = current_user.master_activities.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Activity not found'
    }, status: :not_found
  end

  def master_activity_params
    params.require(:master_activity).permit(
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

  def activity_response(activity)
    {
      id: activity.id,
      organization: activity.organization,
      role: activity.role,
      start_date: activity.start_date,
      end_date: activity.end_date,
      is_current: activity.is_current,
      location: activity.location,
      description: activity.description,
      category: activity.category,
      bullet_points: activity.bullet_points,
      is_archived: activity.is_archived,
      created_at: activity.created_at,
      updated_at: activity.updated_at
    }
  end
end 