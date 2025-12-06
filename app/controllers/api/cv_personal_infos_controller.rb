class Api::CvPersonalInfosController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :set_cv
  before_action :set_cv_personal_info, only: [:show, :update]

  # GET /api/cvs/:cv_id/personal_info
  def show
    render json: {
      success: true,
      cv_personal_info: personal_info_response(@cv_personal_info)
    }
  end

  # POST /api/cvs/:cv_id/personal_info
  def create
    @cv_personal_info = @cv.build_cv_personal_info(cv_personal_info_params)

    if @cv_personal_info.save
      render json: {
        success: true,
        message: 'Personal info created successfully',
        cv_personal_info: personal_info_response(@cv_personal_info)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create personal info',
        errors: @cv_personal_info.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/cvs/:cv_id/personal_info
  def update
    if @cv_personal_info.update(cv_personal_info_params)
      render json: {
        success: true,
        message: 'Personal info updated successfully',
        cv_personal_info: personal_info_response(@cv_personal_info)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update personal info',
        errors: @cv_personal_info.errors.full_messages
      }, status: :unprocessable_entity
    end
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

  def set_cv_personal_info
    @cv_personal_info = @cv.cv_personal_info || @cv.build_cv_personal_info
  end

  def cv_personal_info_params
    params.require(:cv_personal_info).permit(
      :full_name,
      :email,
      :phone,
      :location,
      :linkedin_url,
      :github_url,
      :portfolio_url,
      :summary
    )
  end

  def personal_info_response(personal_info)
    {
      id: personal_info.id,
      full_name: personal_info.full_name,
      email: personal_info.email,
      phone: personal_info.phone,
      location: personal_info.location,
      linkedin_url: personal_info.linkedin_url,
      github_url: personal_info.github_url,
      portfolio_url: personal_info.portfolio_url,
      summary: personal_info.summary,
      created_at: personal_info.created_at,
      updated_at: personal_info.updated_at
    }
  end
end 