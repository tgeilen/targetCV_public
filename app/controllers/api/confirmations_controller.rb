class Api::ConfirmationsController < ApplicationController
  skip_before_action :authenticate_user!
  protect_from_forgery with: :null_session
  before_action :set_default_response_format
  
  # GET /api/users/confirmations?confirmation_token=abcdef
  def show
    user = User.confirm_by_token(params[:confirmation_token])
    
    if user.errors.empty?
      # Sign in the user after successful confirmation using our custom session management
      session[:user_id] = user.id
      
      render json: {
        success: true,
        message: "Your email has been successfully confirmed! Welcome to #{ENV.fetch('APP_NAME', 'cv-tool.com')}!",
        user: {
          id: user.id,
          email: user.email,
          first_name: user.first_name,
          last_name: user.last_name,
          confirmed: true
        }
      }, status: :ok
    else
      render json: {
        success: false,
        message: "Invalid or expired confirmation token",
        errors: user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
  
  # POST /api/users/confirmations
  def create
    user = User.find_by(email: user_params[:email])
    
    if user
      if user.confirmed?
        render json: {
          success: false,
          message: "Email is already confirmed"
        }, status: :unprocessable_entity
      else
        user.send_confirmation_instructions
        render json: {
          success: true,
          message: "Confirmation instructions have been sent to your email address"
        }, status: :ok
      end
    else
      render json: {
        success: false,
        message: "Email address not found"
      }, status: :not_found
    end
  end
  
  private
  
  def user_params
    params.require(:user).permit(:email)
  end
  
  def set_default_response_format
    request.format = :json
  end
end