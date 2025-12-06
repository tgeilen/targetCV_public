class AuthController < ApplicationController
  layout 'auth'
  skip_before_action :authenticate_user!
  before_action :redirect_if_authenticated
  
  def login
    render 'auth/login'
  end

  def signup
    render 'auth/signup'
  end

  def forgot_password
    render 'auth/forgot_password'
  end

  private

  def redirect_if_authenticated
    redirect_to profile_path if current_user
  end
end 