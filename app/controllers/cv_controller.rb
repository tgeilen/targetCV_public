class CvController < ApplicationController
  # Skip all protections for the create route as it's just serving the frontend
  skip_before_action :authenticate_user!
  skip_before_action :verify_authenticity_token
  layout 'application'

  def create
    # Extract parameters for the Vue component
    @cv_id = params[:cv_id]
    @show_sample = params[:sample] == 'true'
    @wizard_mode = params[:wizard] == 'true'
    @mode = determine_mode
    
    # Just render the Vue component with the parameters
    render 'cv/create'
  end

  def download
    cv_data = params[:cv_data]
    
    if user_signed_in?
      # For authenticated users, handle normally (existing logic)
      handle_authenticated_download(cv_data)
    else
      # For guest users, track the anonymous CV before download
      track_anonymous_cv(cv_data)
      handle_guest_download(cv_data)
    end
  end

  def save_draft
    # Save CV data to session for guest users, or to database for authenticated users
    if user_signed_in?
      cv = current_user.cvs.create!(
        title: "Draft CV",
        status: "draft",
        metadata: { source: "web_editor" }
      )
      cv.update!(cv_params.to_h)
      session.delete(:cv_draft) # Clear session data if it exists
      
      render json: { 
        success: true, 
        message: 'Draft saved to your account',
        cv_id: cv.id
      }
    else
      session[:cv_draft] = cv_params.to_h
      
      render json: { 
        success: true, 
        message: 'Draft saved temporarily - create an account to save permanently'
      }
    end
  end

  def load_draft
    # Load CV data from session for guest users, or from database for authenticated users
    draft_data = if user_signed_in? && params[:cv_id]
      current_user.cvs.find(params[:cv_id])&.to_hash
    else
      session[:cv_draft]
    end || default_cv_data
    
    render json: { 
      success: true, 
      data: draft_data 
    }
  end

  private

  def cv_params
    return ActionController::Parameters.new unless params[:cv_data].is_a?(ActionController::Parameters)
    
    params.require(:cv_data).permit(
      personal_info: [:full_name, :email, :phone, :location],
      education_list: [
        :institution, :location, :start_month, :start_year, :end_month, :end_year,
        :program_name, :program_type, :gpa, :is_current, bullet_points: []
      ],
      experience_list: [
        :job_title, :company, :start_month, :start_year, :end_month, :end_year,
        :location, :company_description, :is_current, bullet_points: []
      ],
      activities_list: [
        :organization, :role, :start_month, :start_year, :end_month, :end_year,
        :is_current, bullet_points: []
      ],
      skill_categories: [:name, :content]
    )
  end

  def default_cv_data
    {
      personal_info: {
        full_name: '',
        email: '',
        phone: '',
        location: ''
      },
      education_list: [{
        institution: '',
        location: '',
        start_month: '',
        start_year: '',
        end_month: '',
        end_year: '',
        program_name: '',
        program_type: '',
        gpa: '',
        bullet_points: [''],
        is_current: false
      }],
      experience_list: [{
        job_title: '',
        company: '',
        start_month: '',
        start_year: '',
        end_month: '',
        end_year: '',
        location: '',
        company_description: '',
        bullet_points: [''],
        is_current: false
      }],
      activities_list: [{
        organization: '',
        role: '',
        start_month: '',
        start_year: '',
        end_month: '',
        end_year: '',
        bullet_points: [''],
        is_current: false
      }],
      skill_categories: [{
        name: '',
        content: ''
      }]
    }
  end

  # Determine the mode based on parameters
  def determine_mode
    return 'sample' if @show_sample
    return 'wizard' if @wizard_mode
    return 'edit' if @cv_id.present?
    'new'
  end

  def handle_authenticated_download(cv_data)
    # For authenticated users, just track the download and return success
    # The actual PDF generation happens on the frontend
    render json: { 
      success: true, 
      message: 'CV download ready',
      use_frontend_generation: true
    }
  end

  def handle_guest_download(cv_data)
    # For guest users, just track and return success  
    # The actual PDF generation happens on the frontend
    render json: { 
      success: true, 
      message: 'CV download ready',
      use_frontend_generation: true
    }
  end

  def track_anonymous_cv(cv_data)
    begin
      AnonymousCvTrackingService.track_guest_download(
        cv_data,
        {
          session_id: session.id,
          ip_address: request.remote_ip,
          user_agent: request.user_agent
        }
      )
    rescue => e
      # Log error but don't fail the download
      Rails.logger.error "Failed to track anonymous CV: #{e.message}"
    end
  end
end