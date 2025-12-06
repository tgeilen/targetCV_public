class Api::UsersController < ApplicationController
  skip_before_action :authenticate_user!
  protect_from_forgery with: :null_session # For API requests
  before_action :set_default_response_format

  def create
    @user = User.new(user_params)
    
    if @user.save
      # Automatically sign in the user after successful registration
      session[:user_id] = @user.id
      
      # Save CV data as master data and create CV if provided
      cv_id = nil
      if params[:cv_data].present?
        cv_id = save_cv_data_as_master_data(@user, params[:cv_data])
      end
      
      render json: {
        success: true,
        message: 'Account created successfully! Please check your email to confirm your account.',
        user: {
          id: @user.id,
          email: @user.email,
          full_name: @user.full_name,
          confirmed: @user.confirmed?
        },
        cv_id: cv_id,
        requires_confirmation: !@user.confirmed?
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Registration failed',
        errors: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def signin
    user = User.find_by(email: signin_params[:email])
    
    if user&.valid_password?(signin_params[:password])
      # Check if user has confirmed their email
      unless user.confirmed?
        render json: {
          success: false,
          message: 'Please confirm your email address before signing in. Check your inbox for the confirmation email.',
          requires_confirmation: true,
          user_email: user.email
        }, status: :unauthorized
        return
      end

      begin
        # Create session manually instead of using Devise's sign_in
        session[:user_id] = user.id
        
        # Set remember me cookie if requested
        if signin_params[:remember_me]
          cookies.permanent.signed[:remember_user_token] = user.id
        end
        
        render json: {
          success: true,
          message: 'Signed in successfully',
          user: {
            id: user.id,
            email: user.email,
            full_name: user.full_name,
            confirmed: user.confirmed?
          }
        }
      rescue => e
        # Log the error for debugging
        Rails.logger.error "Signin error: #{e.message}"
        Rails.logger.error e.backtrace.join("\n")
        
        render json: {
          success: false,
          message: 'Authentication failed. Please try again.'
        }, status: :internal_server_error
      end
    else
      render json: {
        success: false,
        message: 'Invalid email or password'
      }, status: :unauthorized
    end
  end

  def signout
    # Clear the session and remember me cookie
    session[:user_id] = nil
    cookies.delete(:remember_user_token)
    
    render json: { success: true, message: 'Signed out successfully' }
  end

  def current
    # Check session-based authentication
    user_id = session[:user_id] || cookies.signed[:remember_user_token]
    
    if user_id && (current_user = User.find_by(id: user_id))
      personal_info = current_user.current_personal_info
      
      render json: {
        success: true,
        user: {
          id: current_user.id,
          email: current_user.email,
          full_name: current_user.full_name,
          confirmed: current_user.confirmed?,
          # Personal info from master data table
          personal_info: personal_info&.to_hash || {},
          education_list: current_user.master_education_entries.active.map do |entry|
            {
              institution: entry.institution,
              location: entry.location,
              start_month: entry.start_month,
              start_year: entry.start_year,
              end_month: entry.end_month,
              end_year: entry.end_year,
              program_name: entry.program_name,
              program_type: entry.program_type,
              gpa: entry.gpa,
              bullet_points: entry.base_bullet_points || [],
              is_current: entry.is_current
            }
          end,
          experience_list: current_user.master_experience_entries.active.map do |entry|
            {
              job_title: entry.job_title,
              company: entry.company,
              start_month: entry.start_month,
              start_year: entry.start_year,
              end_month: entry.end_month,
              end_year: entry.end_year,
              location: entry.location,
              company_description: entry.company_description,
              bullet_points: entry.base_bullet_points || [],
              is_current: entry.is_current
            }
          end,
          activities_list: current_user.master_activities.active.map do |entry|
            {
              organization: entry.organization,
              role: entry.role,
              start_month: entry.start_month,
              start_year: entry.start_year,
              end_month: entry.end_month,
              end_year: entry.end_year,
              bullet_points: entry.base_bullet_points || [],
              is_current: entry.is_current
            }
          end
        }
      }
    else
      render json: { success: false, message: 'Not signed in' }, status: :unauthorized
    end
  end

  def update_profile
    user_id = session[:user_id] || cookies.signed[:remember_user_token]
    
    unless user_id && (current_user = User.find_by(id: user_id))
      render json: { success: false, message: 'Not signed in' }, status: :unauthorized
      return
    end

    begin
      ActiveRecord::Base.transaction do
        profile_data = params[:profile_data]
        
        # Update personal info in master_personal_infos table
        if personal_info = profile_data[:personal_info]
          # Only update if there's actual data to save
          if personal_info[:full_name].present? || personal_info[:email].present? || 
             personal_info[:phone].present? || personal_info[:location].present?
            
            # Find or create personal info record
            master_personal_info = current_user.current_personal_info || current_user.master_personal_infos.build
            
            master_personal_info.update!(
              full_name: personal_info[:full_name],
              email: personal_info[:email],
              phone: personal_info[:phone],
              location: personal_info[:location],
              is_active: true
            )
          end
        end

        # Update education entries
        if education_list = profile_data[:education_list]
          # Clear existing entries
          current_user.master_education_entries.destroy_all
          
          # Create new entries
          education_list.each do |edu_data|
            next if edu_data[:institution].blank? && edu_data[:program_name].blank?
            
            current_user.master_education_entries.create!(
              institution: edu_data[:institution],
              location: edu_data[:location],
              start_month: edu_data[:start_month],
              start_year: edu_data[:start_year],
              end_month: edu_data[:end_month],
              end_year: edu_data[:end_year],
              program_name: edu_data[:program_name],
              program_type: edu_data[:program_type],
              gpa: edu_data[:gpa],
              base_bullet_points: (edu_data[:bullet_points]&.reject(&:blank?) || []).to_json,
              is_current: edu_data[:is_current] || false,
              is_archived: false
            )
          end
        end

        # Update experience entries
        if experience_list = profile_data[:experience_list]
          # Clear existing entries
          current_user.master_experience_entries.destroy_all
          
          # Create new entries
          experience_list.each do |exp_data|
            next if exp_data[:job_title].blank? && exp_data[:company].blank?
            
            current_user.master_experience_entries.create!(
              job_title: exp_data[:job_title],
              company: exp_data[:company],
              start_month: exp_data[:start_month],
              start_year: exp_data[:start_year],
              end_month: exp_data[:end_month],
              end_year: exp_data[:end_year],
              location: exp_data[:location],
              company_description: exp_data[:company_description],
              base_bullet_points: (exp_data[:bullet_points]&.reject(&:blank?) || []).to_json,
              is_current: exp_data[:is_current] || false,
              is_archived: false
            )
          end
        end

        # Update activity entries
        if activities_list = profile_data[:activities_list]
          # Clear existing entries
          current_user.master_activities.destroy_all
          
          # Create new entries
          activities_list.each do |act_data|
            next if act_data[:organization].blank? && act_data[:role].blank?
            
            current_user.master_activities.create!(
              organization: act_data[:organization],
              role: act_data[:role],
              start_month: act_data[:start_month],
              start_year: act_data[:start_year],
              end_month: act_data[:end_month],
              end_year: act_data[:end_year],
              base_bullet_points: (act_data[:bullet_points]&.reject(&:blank?) || []).to_json,
              is_current: act_data[:is_current] || false,
              is_archived: false
            )
          end
        end

        # Update skill categories
        if skill_categories = profile_data[:skill_categories]
          # Clear existing skill categories - assuming we have a master_skills table
          # For now, we'll handle this similar to other sections
          # Note: You may need to create a master_skill_categories table if it doesn't exist
          
          # Create new skill category entries
          skill_categories.each do |skill_data|
            next if skill_data[:name].blank? && skill_data[:content].blank?
            
            # If you have a master_skill_categories table, use this:
            # current_user.master_skill_categories.create!(
            #   category_name: skill_data[:name],
            #   content: skill_data[:content],
            #   is_archived: false
            # )
            
            # For now, we'll skip saving skills until the master_skill_categories table is set up
            Rails.logger.info "Skill category data received: #{skill_data[:name]} - #{skill_data[:content]}"
          end
        end
      end

      render json: {
        success: true,
        message: 'Profile updated successfully'
      }

    rescue => e
      Rails.logger.error "Profile update error: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'Failed to update profile. Please try again.'
      }, status: :unprocessable_entity
    end
  end

  def dashboard
    user_id = session[:user_id] || cookies.signed[:remember_user_token]
    
    unless user_id && (current_user = User.find_by(id: user_id))
      render json: { success: false, message: 'Not signed in' }, status: :unauthorized
      return
    end

    begin
      # Fetch all user's CVs with related data
      cvs = current_user.cvs.includes(:cv_exports).order(created_at: :desc)
      
      # Group CVs by month and year
      grouped_cvs = cvs.group_by do |cv|
        date = cv.created_at
        {
          year: date.year,
          month: date.month,
          month_name: date.strftime('%B'),
          sort_key: "#{date.year}-#{date.month.to_s.rjust(2, '0')}"
        }
      end

      # Sort groups by year and month (newest first)
      sorted_groups = grouped_cvs.sort_by { |group_key, _| group_key[:sort_key] }.reverse

      # Format the response
      cv_groups = sorted_groups.map do |group_key, group_cvs|
        {
          year: group_key[:year],
          month: group_key[:month],
          month_name: group_key[:month_name],
          display_name: "#{group_key[:month_name]} #{group_key[:year]}",
          cvs: group_cvs.map do |cv|
            latest_export = cv.cv_exports.order(created_at: :desc).first
            
            {
              id: cv.id,
              title: cv.title,
              description: cv.description,
              target_role: cv.target_role,
              target_company: cv.target_company,
              status: cv.status,
              created_at: cv.created_at,
              updated_at: cv.updated_at,
              formatted_date: cv.created_at.strftime('%B %d, %Y'),
              last_exported: latest_export&.created_at,
              export_count: cv.cv_exports.count,
              preview_url: "/api/cvs/#{cv.id}/preview"
            }
          end
        }
      end

      render json: {
        success: true,
        user: {
          id: current_user.id,
          full_name: current_user.full_name,
          email: current_user.email,
          email_confirmed: current_user.confirmed?
        },
        cv_groups: cv_groups,
        total_cvs: cvs.count
      }

    rescue => e
      Rails.logger.error "Dashboard error: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'Failed to load dashboard data'
      }, status: :internal_server_error
    end
  end

  def master_data_for_cv
    unless user_signed_in?
      render json: { success: false, message: 'Authentication required' }, status: :unauthorized
      return
    end

    begin
      master_data = {
        education_entries: current_user.master_education_entries.active.by_recency.map do |entry|
          {
            id: entry.id,
            institution: entry.institution,
            location: entry.location,
            program_name: entry.program_name,
            program_type: entry.program_type,
            field_of_study: entry.field_of_study,
            gpa: entry.gpa,
            start_month: entry.start_month,
            start_year: entry.start_year,
            end_month: entry.end_month,
            end_year: entry.end_year,
            is_current: entry.is_current,
            base_bullet_points: entry.base_bullet_points,
            all_achievements: entry.all_achievements
          }
        end,
        experience_entries: current_user.master_experience_entries.active.by_recency.map do |entry|
          {
            id: entry.id,
            job_title: entry.job_title,
            company: entry.company,
            company_url: entry.company_url,
            location: entry.location,
            employment_type: entry.employment_type,
            company_description: entry.company_description,
            start_month: entry.start_month,
            start_year: entry.start_year,
            end_month: entry.end_month,
            end_year: entry.end_year,
            is_current: entry.is_current,
            base_bullet_points: entry.base_bullet_points,
            all_achievements: entry.all_achievements,
            skills_used: entry.skills_used,
            projects_worked_on: entry.projects_worked_on
          }
        end,
        activities: current_user.master_activities.active.by_recency.map do |entry|
          {
            id: entry.id,
            organization: entry.organization,
            role: entry.role,
            location: entry.location,
            activity_type: entry.activity_type,
            url: entry.url,
            start_month: entry.start_month,
            start_year: entry.start_year,
            end_month: entry.end_month,
            end_year: entry.end_year,
            is_current: entry.is_current,
            base_bullet_points: entry.base_bullet_points,
            all_achievements: entry.all_achievements,
            skills_demonstrated: entry.skills_demonstrated
          }
        end,
        skills: current_user.master_skills.active.by_category.map do |entry|
          {
            id: entry.id,
            name: entry.name,
            category: entry.category,
            proficiency_level: entry.proficiency_level,
            years_experience: entry.years_experience,
            context_used: entry.context_used,
            is_certified: entry.is_certified
          }
        end
      }

      render json: {
        success: true,
        master_data: master_data
      }

    rescue => e
      Rails.logger.error "Error fetching master data: #{e.message}"
      render json: {
        success: false,
        message: 'Failed to fetch profile data'
      }, status: :internal_server_error
    end
  end

  def resend_confirmation
    user_id = session[:user_id] || cookies.signed[:remember_user_token]
    
    unless user_id && (current_user = User.find_by(id: user_id))
      render json: { success: false, message: 'Not signed in' }, status: :unauthorized
      return
    end

    begin
      if current_user.confirmed?
        render json: {
          success: false,
          message: 'Your email is already confirmed'
        }, status: :unprocessable_entity
        return
      end

      current_user.send_confirmation_instructions
      
      render json: {
        success: true,
        message: 'Confirmation email sent successfully'
      }
    rescue => e
      Rails.logger.error "Resend confirmation error: #{e.message}"
      
      render json: {
        success: false,
        message: 'Failed to send confirmation email'
      }, status: :internal_server_error
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :first_name, :last_name)
  end

  def signin_params
    params.require(:user).permit(:email, :password, :remember_me)
  end

  def set_default_response_format
    request.format = :json
  end

  def user_signed_in?
    session[:user_id].present? || cookies.signed[:remember_user_token].present?
  end

  def current_user
    @current_user ||= begin
      user_id = session[:user_id] || cookies.signed[:remember_user_token]
      User.find_by(id: user_id) if user_id
    end
  end

  def profile_params
    params.require(:profile_data).permit(
      personal_info: [:full_name, :email, :phone, :location],
      education_list: [:institution, :location, :start_month, :start_year, :end_month, :end_year, :program_name, :program_type, :gpa, :is_current, bullet_points: []],
      experience_list: [:job_title, :company, :start_month, :start_year, :end_month, :end_year, :location, :company_description, :is_current, bullet_points: []],
      activities_list: [:organization, :role, :start_month, :start_year, :end_month, :end_year, :is_current, bullet_points: []],
      skill_categories: [:name, :content]
    )
  end

  def save_cv_data_as_master_data(user, cv_data)
    ActiveRecord::Base.transaction do
      # Save personal info - handle both camelCase and snake_case
      personal_info_data = cv_data[:personal_info] || cv_data[:personalInfo]
      if personal_info_data.present?
        user.master_personal_infos.create!(
          full_name: personal_info_data[:full_name] || personal_info_data[:fullName],
          email: personal_info_data[:email],
          phone: personal_info_data[:phone],
          location: personal_info_data[:location],
          is_active: true
        )
      end

      # Save education entries - handle both camelCase and snake_case
      education_data = cv_data[:education_list] || cv_data[:educationList]
      if education_data.present?
        education_data.each do |edu|
          next if (edu[:institution].blank? && edu[:program_name].blank? && 
                   edu[:programName].blank?)
          
          user.master_education_entries.create!(
            institution: edu[:institution],
            location: edu[:location],
            program_name: edu[:program_name] || edu[:programName],
            program_type: edu[:program_type] || edu[:programType],
            gpa: edu[:gpa],
            start_month: edu[:start_month] || edu[:startMonth],
            start_year: edu[:start_year] || edu[:startYear],
            end_month: edu[:end_month] || edu[:endMonth],
            end_year: edu[:end_year] || edu[:endYear],
            is_current: edu[:is_current] || edu[:isCurrent] || false,
            base_bullet_points: ((edu[:bullet_points] || edu[:bulletPoints])&.reject(&:blank?) || []).to_json,
            is_archived: false
          )
        end
      end

      # Save experience entries - handle both camelCase and snake_case
      experience_data = cv_data[:experience_list] || cv_data[:experienceList]
      if experience_data.present?
        experience_data.each do |exp|
          next if (exp[:job_title].blank? && exp[:jobTitle].blank? && 
                   exp[:company].blank?)
          
          user.master_experience_entries.create!(
            job_title: exp[:job_title] || exp[:jobTitle],
            company: exp[:company],
            location: exp[:location],
            company_description: exp[:company_description] || exp[:companyDescription],
            start_month: exp[:start_month] || exp[:startMonth],
            start_year: exp[:start_year] || exp[:startYear],
            end_month: exp[:end_month] || exp[:endMonth],
            end_year: exp[:end_year] || exp[:endYear],
            is_current: exp[:is_current] || exp[:isCurrent] || false,
            base_bullet_points: ((exp[:bullet_points] || exp[:bulletPoints])&.reject(&:blank?) || []).to_json,
            is_archived: false
          )
        end
      end

      # Save activity entries - handle both camelCase and snake_case
      activities_data = cv_data[:activities_list] || cv_data[:activitiesList]
      if activities_data.present?
        activities_data.each do |act|
          next if (act[:organization].blank? && act[:role].blank?)
          
          user.master_activities.create!(
            organization: act[:organization],
            role: act[:role],
            start_month: act[:start_month] || act[:startMonth],
            start_year: act[:start_year] || act[:startYear],
            end_month: act[:end_month] || act[:endMonth],
            end_year: act[:end_year] || act[:endYear],
            is_current: act[:is_current] || act[:isCurrent] || false,
            base_bullet_points: ((act[:bullet_points] || act[:bulletPoints])&.reject(&:blank?) || []).to_json,
            is_archived: false
          )
        end
      end

      # Create a CV record from the data
      cv = user.cvs.create!(
        title: "#{user.full_name}'s CV - #{Time.current.strftime('%Y-%m-%d %H:%M')}",
        target_role: cv_data[:target_role] || 'General Application'
      )

      # Create CV entries from the provided data
      create_cv_entries_from_data(cv, cv_data)
      
      return cv.id
    end
  rescue => e
    Rails.logger.error "Error saving CV data as master data: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    return nil
  end

  def create_cv_entries_from_data(cv, cv_data)
    # Create CV personal info - handle both camelCase and snake_case
    personal_info_data = cv_data[:personal_info] || cv_data[:personalInfo]
    if personal_info_data.present?
      cv.create_cv_personal_info!(
        full_name: personal_info_data[:full_name] || personal_info_data[:fullName],
        email: personal_info_data[:email],
        phone: personal_info_data[:phone],
        location: personal_info_data[:location]
      )
    end

    # Create CV education entries - handle both camelCase and snake_case
    education_data = cv_data[:education_list] || cv_data[:educationList]
    if education_data.present?
      education_data.each_with_index do |edu, index|
        next if (edu[:institution].blank? && edu[:program_name].blank? && 
                 edu[:programName].blank?)
        
        cv.cv_education_entries.create!(
          institution: edu[:institution],
          location: edu[:location],
          program_name: edu[:program_name] || edu[:programName],
          program_type: edu[:program_type] || edu[:programType],
          gpa: edu[:gpa],
          start_month: edu[:start_month] || edu[:startMonth],
          start_year: edu[:start_year] || edu[:startYear],
          end_month: edu[:end_month] || edu[:endMonth],
          end_year: edu[:end_year] || edu[:endYear],
          is_current: edu[:is_current] || edu[:isCurrent] || false,
          bullet_points: ((edu[:bullet_points] || edu[:bulletPoints])&.reject(&:blank?) || []).to_json,
          sort_order: index
        )
      end
    end

    # Create CV experience entries - handle both camelCase and snake_case
    experience_data = cv_data[:experience_list] || cv_data[:experienceList]
    if experience_data.present?
      experience_data.each_with_index do |exp, index|
        next if (exp[:job_title].blank? && exp[:jobTitle].blank? && 
                 exp[:company].blank?)
        
        cv.cv_experience_entries.create!(
          job_title: exp[:job_title] || exp[:jobTitle],
          company: exp[:company],
          location: exp[:location],
          company_description: exp[:company_description] || exp[:companyDescription],
          start_month: exp[:start_month] || exp[:startMonth],
          start_year: exp[:start_year] || exp[:startYear],
          end_month: exp[:end_month] || exp[:endMonth],
          end_year: exp[:end_year] || exp[:endYear],
          is_current: exp[:is_current] || exp[:isCurrent] || false,
          bullet_points: ((exp[:bullet_points] || exp[:bulletPoints])&.reject(&:blank?) || []).to_json,
          sort_order: index
        )
      end
    end

    # Create CV activity entries - handle both camelCase and snake_case
    activities_data = cv_data[:activities_list] || cv_data[:activitiesList]
    if activities_data.present?
      activities_data.each_with_index do |act, index|
        next if (act[:organization].blank? && act[:role].blank?)
        
        cv.cv_activity_entries.create!(
          organization: act[:organization],
          role: act[:role],
          start_month: act[:start_month] || act[:startMonth],
          start_year: act[:start_year] || act[:startYear],
          end_month: act[:end_month] || act[:endMonth],
          end_year: act[:end_year] || act[:endYear],
          is_current: act[:is_current] || act[:isCurrent] || false,
          bullet_points: ((act[:bullet_points] || act[:bulletPoints])&.reject(&:blank?) || []).to_json,
          sort_order: index
        )
      end
    end
  end
end