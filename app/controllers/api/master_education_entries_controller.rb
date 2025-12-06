class Api::MasterEducationEntriesController < ApplicationController
  before_action :authenticated_user_required
  before_action :set_master_education_entry, only: [:show, :update, :destroy]
  
  # GET /api/master_education_entries
  def index
    @master_education_entries = current_user.master_education_entries
                                         .active
                                         .order(start_date: :desc)
    
    render json: {
      success: true,
      master_education_entries: @master_education_entries.map { |entry| education_response(entry) }
    }
  end

  # GET /api/master_education_entries/:id
  def show
    render json: {
      success: true,
      master_education_entry: education_response(@master_education_entry)
    }
  end

  # POST /api/master_education_entries
  def create
    @master_education_entry = current_user.master_education_entries.build(master_education_entry_params)

    if @master_education_entry.save
      render json: {
        success: true,
        message: 'Education entry created successfully',
        master_education_entry: education_response(@master_education_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create education entry',
        errors: @master_education_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/master_education_entries/:id
  def update
    if @master_education_entry.update(master_education_entry_params)
      render json: {
        success: true,
        message: 'Education entry updated successfully',
        master_education_entry: education_response(@master_education_entry)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update education entry',
        errors: @master_education_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/master_education_entries/:id
  def destroy
    @master_education_entry.update(is_archived: true)
    
    render json: {
      success: true,
      message: 'Education entry archived successfully'
    }
  end

  private

  def set_master_education_entry
    @master_education_entry = current_user.master_education_entries.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Education entry not found'
    }, status: :not_found
  end

  def master_education_entry_params
    params.require(:master_education_entry).permit(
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

  def education_response(entry)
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
      is_archived: entry.is_archived,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end
end 