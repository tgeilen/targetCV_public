class UsersController < ApplicationController
  before_action :authenticate_user!, except: [:new, :create]

  def profile
    # Render the user profile page
    render 'users/profile'
  end
end 