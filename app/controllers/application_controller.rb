class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  
  # Devise configuration - let individual controllers decide authentication requirements
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :authenticate_user!, unless: :skip_authentication?
  protect_from_forgery with: :exception
  skip_forgery_protection if: :skip_csrf?

  # SPA entry point
  def spa
    render 'application/spa', layout: false
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name])
  end

  # Override Devise's current_user method to work with session-based auth
  def current_user
    return @current_user if defined?(@current_user)
    
    user_id = session[:user_id] || cookies.signed[:remember_user_token]
    @current_user = user_id ? User.find_by(id: user_id) : nil
  end

  # Override Devise's user_signed_in? method
  def user_signed_in?
    current_user.present?
  end

  # Helper method to check if user is authenticated for API responses
  def authenticated_user_required
    unless user_signed_in?
      render json: { success: false, message: 'Authentication required' }, status: :unauthorized
    end
  end

  # Helper to determine if authentication should be skipped
  def skip_authentication?
    devise_controller? || # Skip for Devise controllers
    is_a?(Api::UsersController) || # Skip for user registration/login
    is_a?(Api::MasterDataController) || # Skip for master data controller (uses its own auth)
    is_a?(AuthController) || # Skip for auth pages
    is_a?(HomeController) || # Skip for home page
    is_a?(CvController) || # Skip for CV creation
    (is_a?(Api::CvsController) && action_name == 'create') || # Skip for CV API creation
    (action_name == 'spa') # Skip authentication for SPA entry point
  end

  # Helper to determine if CSRF protection should be skipped
  def skip_csrf?
    api_request? || # Skip for API requests
    is_a?(CvController) # Skip for CV routes
  end

  # Helper to determine if request is an API request
  def api_request?
    request.format.json? || # JSON requests
    request.path.start_with?('/api/') || # API namespace
    request.path.start_with?('/auth/') # Legacy auth endpoints
  end

  private

  def after_sign_in_path_for(resource)
    profile_path
  end

  def after_sign_out_path_for(resource)
    root_path
  end
end
