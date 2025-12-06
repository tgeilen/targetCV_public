class Api::MasterExperienceEntriesController < ApplicationController
  before_action :authenticated_user_required
  before_action :set_master_experience_entry, only: [:show, :update, :destroy]
  
  # GET /api/master_experience_entries
  def index
    @master_experience_entries = current_user.master_experience_entries
                                          .active
                                          .order(start_date: :desc)
    
    render json: {
      success: true,
      master_experience_entries: @master_experience_entries.map { |entry| experience_response(entry) }
    }
  end

  # GET /api/master_experience_entries/:id
  def show
    render json: {
      success: true,
      master_experience_entry: experience_response(@master_experience_entry)
    }
  end

  # POST /api/master_experience_entries
  def create
    @master_experience_entry = current_user.master_experience_entries.build(master_experience_entry_params)

    if @master_experience_entry.save
      render json: {
        success: true,
        message: 'Experience entry created successfully',
        master_experience_entry: experience_response(@master_experience_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create experience entry',
        errors: @master_experience_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/master_experience_entries/:id
  def update
    if @master_experience_entry.update(master_experience_entry_params)
      render json: {
        success: true,
        message: 'Experience entry updated successfully',
        master_experience_entry: experience_response(@master_experience_entry)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update experience entry',
        errors: @master_experience_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/master_experience_entries/:id
  def destroy
    @master_experience_entry.update(is_archived: true)
    
    render json: {
      success: true,
      message: 'Experience entry archived successfully'
    }
  end

  private

  def set_master_experience_entry
    @master_experience_entry = current_user.master_experience_entries.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Experience entry not found'
    }, status: :not_found
  end

  def master_experience_entry_params
    params.require(:master_experience_entry).permit(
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

  def experience_response(entry)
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
      is_archived: entry.is_archived,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end
end 