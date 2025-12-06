class Api::PasswordsController < Devise::PasswordsController
  respond_to :json
  
  # POST /users/password
  def create
    self.resource = resource_class.send_reset_password_instructions(resource_params)
    
    if successfully_sent?(resource)
      render json: {
        success: true,
        message: "Password reset instructions have been sent to your email address"
      }, status: :ok
    else
      render json: {
        success: false,
        message: "Unable to send password reset instructions",
        errors: resource.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
  
  # PUT /users/password
  def update
    self.resource = resource_class.reset_password_by_token(resource_params)
    
    if resource.errors.empty?
      # Don't automatically sign in after password reset for security
      render json: {
        success: true,
        message: "Your password has been changed successfully. Please sign in with your new password."
      }, status: :ok
    else
      render json: {
        success: false,
        message: "Unable to reset password",
        errors: resource.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
  
  private
  
  def resource_params
    params.require(:user).permit(:email, :password, :password_confirmation, :reset_password_token)
  end
  
  def after_resetting_password_path_for(resource)
    # This won't be used since we're responding with JSON
    # But required by Devise
    "#{ENV.fetch('APP_URL', 'http://localhost:3000')}/login"
  end
end