class Api::CvsController < ApplicationController
  before_action :authenticate_user!, except: [:increment_export]
  before_action :set_cv, only: [:show, :update, :destroy, :increment_export]

  def create
    # Ensure user is authenticated for CV creation
    unless user_signed_in?
      return render json: {
        success: false,
        message: 'Please sign in or create an account to save your CV',
        require_auth: true
      }, status: :unauthorized
    end

    begin
      ActiveRecord::Base.transaction do
        # Create CV with basic attributes
        basic_params = cv_params.except(:personal_info, :education_list, :experience_list, :activities_list)
        @cv = current_user.cvs.create!(basic_params)
        
        # Handle nested CV data
        if params[:cv][:personal_info].present?
          update_personal_info(params[:cv][:personal_info])
        end
        
        if params[:cv][:education_list].present?
          update_education_entries(params[:cv][:education_list])
        end
        
        if params[:cv][:experience_list].present?
          update_experience_entries(params[:cv][:experience_list])
        end
        
        if params[:cv][:activities_list].present?
          update_activity_entries(params[:cv][:activities_list])
        end
        
        # Update snapshots for better performance
        update_snapshots
        
        render json: {
          success: true,
          message: 'CV saved successfully',
          cv: cv_response(@cv)
        }, status: :created
      end
    rescue => e
      Rails.logger.error "Error creating CV: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'Failed to save CV',
        errors: [e.message]
      }, status: :unprocessable_entity
    end
  end

  def show
    render json: {
      success: true,
      cv: cv_response(@cv)
    }
  end

  def update
    begin
      ActiveRecord::Base.transaction do
        # Update basic CV attributes
        basic_params = cv_params.except(:personal_info, :education_list, :experience_list, :activities_list)
        @cv.update!(basic_params)
        
        # Handle nested CV data
        if params[:cv][:personal_info].present?
          update_personal_info(params[:cv][:personal_info])
        end
        
        if params[:cv][:education_list].present?
          update_education_entries(params[:cv][:education_list])
        end
        
        if params[:cv][:experience_list].present?
          update_experience_entries(params[:cv][:experience_list])
        end
        
        if params[:cv][:activities_list].present?
          update_activity_entries(params[:cv][:activities_list])
        end
        
        # Update snapshots for better performance
        update_snapshots
        
        render json: {
          success: true,
          message: 'CV updated successfully',
          cv: cv_response(@cv)
        }
      end
    rescue => e
      Rails.logger.error "Error updating CV: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'Failed to update CV',
        errors: [e.message]
      }, status: :unprocessable_entity
    end
  end

  def destroy
    @cv.destroy
    
    render json: {
      success: true,
      message: 'CV deleted successfully'
    }
  end

  def duplicate
    # Ensure user is authenticated
    unless user_signed_in?
      return render json: {
        success: false,
        message: 'Authentication required',
        require_auth: true
      }, status: :unauthorized
    end

    begin
      # Find the source CV to duplicate
      source_cv = current_user.cvs.find(params[:id])
      
      ActiveRecord::Base.transaction do
        # Create new CV with updated metadata
        new_cv = current_user.cvs.create!(
          title: params[:cv][:title],
          description: params[:cv][:description],
          target_role: params[:cv][:target_role],
          target_company: params[:cv][:target_company],
          status: 'draft'
        )

        # Duplicate personal info
        if source_cv.cv_personal_info
          new_cv.create_cv_personal_info!(
            source_cv.cv_personal_info.attributes.except('id', 'cv_id', 'created_at', 'updated_at')
          )
        end

        # Duplicate education entries
        source_cv.cv_education_entries.order(:sort_order).each do |entry|
          new_entry = new_cv.cv_education_entries.create!(
            entry.attributes.except('id', 'cv_id', 'created_at', 'updated_at')
          )
          
          # Copy reference documents with actual blob files
          entry.reference_documents.each do |ref_doc|
            begin
              # Copy the actual blob file in Azure storage
              new_blob_key = AzureBlobService.copy_blob(
                ref_doc.azure_blob_key,
                ref_doc.azure_container,
                ref_doc.original_filename
              )
              
              # Create a copy of the reference document for the new entry
              new_entry.reference_documents.create!(
                title: ref_doc.title,
                description: ref_doc.description,
                document_type: ref_doc.document_type,
                azure_blob_key: new_blob_key,
                azure_container: ref_doc.azure_container,
                original_filename: ref_doc.original_filename,
                content_type: ref_doc.content_type,
                file_size_bytes: ref_doc.file_size_bytes,
                sort_order: ref_doc.sort_order,
                is_verified: ref_doc.is_verified
              )
              
              Rails.logger.info "Successfully copied reference document blob during CV duplication: #{ref_doc.original_filename}"
            rescue => e
              Rails.logger.error "Failed to copy reference document blob during CV duplication: #{e.message}"
              # Continue without the reference document rather than failing the entire duplication
            end
          end
          
          # Update the has_references flag
          new_entry.update_column(:has_references, new_entry.reference_documents.exists?)
        end

        # Duplicate experience entries
        source_cv.cv_experience_entries.order(:sort_order).each do |entry|
          new_entry = new_cv.cv_experience_entries.create!(
            entry.attributes.except('id', 'cv_id', 'created_at', 'updated_at')
          )
          
          # Copy reference documents with actual blob files
          entry.reference_documents.each do |ref_doc|
            begin
              # Copy the actual blob file in Azure storage
              new_blob_key = AzureBlobService.copy_blob(
                ref_doc.azure_blob_key,
                ref_doc.azure_container,
                ref_doc.original_filename
              )
              
              # Create a copy of the reference document for the new entry
              new_entry.reference_documents.create!(
                title: ref_doc.title,
                description: ref_doc.description,
                document_type: ref_doc.document_type,
                azure_blob_key: new_blob_key,
                azure_container: ref_doc.azure_container,
                original_filename: ref_doc.original_filename,
                content_type: ref_doc.content_type,
                file_size_bytes: ref_doc.file_size_bytes,
                sort_order: ref_doc.sort_order,
                is_verified: ref_doc.is_verified
              )
              
              Rails.logger.info "Successfully copied reference document blob during CV duplication: #{ref_doc.original_filename}"
            rescue => e
              Rails.logger.error "Failed to copy reference document blob during CV duplication: #{e.message}"
              # Continue without the reference document rather than failing the entire duplication
            end
          end
          
          # Update the has_references flag
          new_entry.update_column(:has_references, new_entry.reference_documents.exists?)
        end

        # Duplicate activity entries
        source_cv.cv_activity_entries.order(:sort_order).each do |entry|
          new_entry = new_cv.cv_activity_entries.create!(
            entry.attributes.except('id', 'cv_id', 'created_at', 'updated_at')
          )
          
          # Copy reference documents with actual blob files
          entry.reference_documents.each do |ref_doc|
            begin
              # Copy the actual blob file in Azure storage
              new_blob_key = AzureBlobService.copy_blob(
                ref_doc.azure_blob_key,
                ref_doc.azure_container,
                ref_doc.original_filename
              )
              
              # Create a copy of the reference document for the new entry
              new_entry.reference_documents.create!(
                title: ref_doc.title,
                description: ref_doc.description,
                document_type: ref_doc.document_type,
                azure_blob_key: new_blob_key,
                azure_container: ref_doc.azure_container,
                original_filename: ref_doc.original_filename,
                content_type: ref_doc.content_type,
                file_size_bytes: ref_doc.file_size_bytes,
                sort_order: ref_doc.sort_order,
                is_verified: ref_doc.is_verified
              )
              
              Rails.logger.info "Successfully copied reference document blob during CV duplication: #{ref_doc.original_filename}"
            rescue => e
              Rails.logger.error "Failed to copy reference document blob during CV duplication: #{e.message}"
              # Continue without the reference document rather than failing the entire duplication
            end
          end
          
          # Update the has_references flag
          new_entry.update_column(:has_references, new_entry.reference_documents.exists?)
        end

        # Duplicate skill entries if they exist
        if source_cv.respond_to?(:cv_skill_entries)
          source_cv.cv_skill_entries.order(:sort_order).each do |entry|
            new_cv.cv_skill_entries.create!(
              entry.attributes.except('id', 'cv_id', 'created_at', 'updated_at')
            )
          end
        end

        render json: {
          success: true,
          message: 'CV duplicated successfully',
          cv: cv_response(new_cv)
        }, status: :created
      end

    rescue ActiveRecord::RecordNotFound
      render json: {
        success: false,
        message: 'Source CV not found'
      }, status: :not_found
    rescue => e
      Rails.logger.error "Error duplicating CV: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'Failed to duplicate CV. Please try again.'
      }, status: :internal_server_error
    end
  end

  def create_from_master
    # Ensure user is authenticated
    unless user_signed_in?
      return render json: {
        success: false,
        message: 'Authentication required',
        require_auth: true
      }, status: :unauthorized
    end

    begin
      ActiveRecord::Base.transaction do
        # Create the CV record
        @cv = current_user.cvs.create!(
          title: params[:cv][:title],
          description: params[:cv][:description],
          target_role: params[:cv][:target_role],
          target_company: params[:cv][:target_company],
          status: params[:cv][:status] || 'draft'
        )

        # Get user's personal info for the CV
        personal_info = current_user.current_personal_info
        if personal_info
          @cv.create_cv_personal_info!(
            full_name: personal_info.full_name,
            email: personal_info.email,
            phone: personal_info.phone,
            location: personal_info.location,
            linkedin_url: personal_info.linkedin_url,
            github_url: personal_info.github_url,
            website: personal_info.portfolio_url,
            professional_summary: personal_info.summary
          )
        else
          # If no personal info exists, create with basic user data from Devise
          @cv.create_cv_personal_info!(
            full_name: current_user.full_name,
            email: current_user.email, # This is available from Devise
            phone: '',
            location: '',
            linkedin_url: '',
            github_url: '',
            website: '',
            professional_summary: ''
          )
        end

        # Add selected education entries
        if params[:selected_entries][:education_ids].present?
          education_entries = current_user.master_education_entries.where(id: params[:selected_entries][:education_ids])
          education_entries.each_with_index do |master_entry, index|
            @cv.cv_education_entries.create!(
              master_entry.to_cv_entry_attributes.merge(
                master_education_entry: master_entry,
                sort_order: index
              )
            )
          end
        end

        # Add selected experience entries
        if params[:selected_entries][:experience_ids].present?
          experience_entries = current_user.master_experience_entries.where(id: params[:selected_entries][:experience_ids])
          experience_entries.each_with_index do |master_entry, index|
            @cv.cv_experience_entries.create!(
              master_entry.to_cv_entry_attributes.merge(
                master_experience_entry: master_entry,
                sort_order: index
              )
            )
          end
        end

        # Add selected activity entries
        if params[:selected_entries][:activity_ids].present?
          activity_entries = current_user.master_activities.where(id: params[:selected_entries][:activity_ids])
          activity_entries.each_with_index do |master_entry, index|
            @cv.cv_activity_entries.create!(
              master_entry.to_cv_entry_attributes.merge(
                master_activity: master_entry,
                sort_order: index
              )
            )
          end
        end

        # Create a snapshot of the master data for this CV
        @cv.create_master_data_snapshot!

        render json: {
          success: true,
          message: 'CV created successfully from your profile data',
          cv: cv_response(@cv)
        }, status: :created
      end

    rescue => e
      Rails.logger.error "Error creating CV from master data: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'Failed to create CV. Please try again.'
      }, status: :internal_server_error
    end
  end

  def create_from_upload
    # Ensure user is authenticated
    unless user_signed_in?
      return render json: {
        success: false,
        message: 'Authentication required',
        require_auth: true
      }, status: :unauthorized
    end

    begin
      # Validate file presence
      unless params[:file].present?
        return render json: {
          success: false,
          message: 'No file uploaded'
        }, status: :bad_request
      end

      # Validate CV metadata
      unless params[:cv].present? && params[:cv][:title].present? && params[:cv][:target_role].present?
        return render json: {
          success: false,
          message: 'CV title and target role are required'
        }, status: :bad_request
      end

      ActiveRecord::Base.transaction do
        # Parse the uploaded CV using our CV parser service
        parser_result = CvParserService.parse_cv_upload(params[:file], current_user)
        
        unless parser_result[:success]
          return render json: {
            success: false,
            message: parser_result[:error] || 'Failed to parse CV'
          }, status: :unprocessable_entity
        end

        # Create the CV record with metadata
        @cv = current_user.cvs.create!(
          title: params[:cv][:title],
          description: params[:cv][:description],
          target_role: params[:cv][:target_role],
          target_company: params[:cv][:target_company],
          status: 'draft'
        )

        # Create CV from parsed data
        cv_data = parser_result[:cv_data]
        
        # Create personal info from parsed data
        if cv_data[:personal_info].present?
          personal_info = cv_data[:personal_info]
          @cv.create_cv_personal_info!(
            full_name: personal_info[:full_name] || '',
            email: personal_info[:email] || '',
            phone: personal_info[:phone] || '',
            location: personal_info[:location] || '',
            linkedin_url: personal_info[:linkedin_url] || '',
            github_url: personal_info[:github_url] || '',
            website: personal_info[:website] || '',
            professional_summary: personal_info[:professional_summary] || ''
          )
        end

        # Create education entries from parsed data
        if cv_data[:education_list].present?
          cv_data[:education_list].each_with_index do |edu, index|
            @cv.cv_education_entries.create!(
              institution: edu[:institution] || '',
              location: edu[:location] || '',
              program_name: edu[:program_name] || '',
              program_type: edu[:program_type] || '',
              field_of_study: edu[:field_of_study] || '',
              gpa: edu[:gpa] || '',
              start_month: edu[:start_month],
              start_year: edu[:start_year],
              end_month: edu[:end_month],
              end_year: edu[:end_year],
              is_current: edu[:is_current] || false,
              bullet_points: edu[:bullet_points] || [],
              sort_order: index
            )
          end
        end

        # Create experience entries from parsed data
        if cv_data[:experience_list].present?
          cv_data[:experience_list].each_with_index do |exp, index|
            @cv.cv_experience_entries.create!(
              job_title: exp[:job_title] || '',
              company: exp[:company] || '',
              company_url: exp[:company_url] || '',
              location: exp[:location] || '',
              employment_type: exp[:employment_type] || '',
              company_description: exp[:company_description] || '',
              start_month: exp[:start_month],
              start_year: exp[:start_year],
              end_month: exp[:end_month],
              end_year: exp[:end_year],
              is_current: exp[:is_current] || false,
              bullet_points: exp[:bullet_points] || [],
              highlighted_skills: exp[:highlighted_skills] || [],
              highlighted_projects: exp[:highlighted_projects] || [],
              sort_order: index
            )
          end
        end

        # Create activity entries from parsed data
        if cv_data[:activities_list].present?
          cv_data[:activities_list].each_with_index do |act, index|
            @cv.cv_activity_entries.create!(
              organization: act[:organization] || '',
              role: act[:role] || '',
              location: act[:location] || '',
              activity_type: act[:activity_type] || '',
              url: act[:url] || '',
              start_month: act[:start_month],
              start_year: act[:start_year],
              end_month: act[:end_month],
              end_year: act[:end_year],
              is_current: act[:is_current] || false,
              bullet_points: act[:bullet_points] || [],
              sort_order: index
            )
          end
        end

        # Create skill categories from parsed data
        if cv_data[:skill_categories_list].present?
          cv_data[:skill_categories_list].each_with_index do |skill, index|
            @cv.cv_skill_category_entries.create!(
              category_name: skill[:category_name] || '',
              content: skill[:content] || '',
              sort_order: index
            )
          end
        end

        render json: {
          success: true,
          message: 'CV created successfully from uploaded file',
          cv: cv_response(@cv)
        }, status: :created
      end

    rescue => e
      Rails.logger.error "Error creating CV from upload: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'Failed to create CV from upload. Please try again.'
      }, status: :internal_server_error
    end
  end

  def increment_export
    # Track CV export/download event
    begin
      # Create export record
      @cv.cv_exports.create!(
        user: current_user,
        export_format: params[:format] || 'pdf',
        file_name: params[:filename] || "#{@cv.title.parameterize}.pdf",
        target_role: @cv.target_role,
        target_company: @cv.target_company,
        ip_address: request.remote_ip,
        user_agent: request.user_agent
      )

      render json: {
        success: true,
        message: 'Export tracked successfully'
      }
    rescue => e
      Rails.logger.error "Error tracking export: #{e.message}"
      render json: {
        success: false,
        message: 'Failed to track export'
      }, status: :unprocessable_entity
    end
  end

  private

  def set_cv
    if user_signed_in?
      @cv = current_user.cvs.find(params[:id])
    else
      # Allow access to public CVs or guest CVs for tracking
      @cv = Cv.find(params[:id])
    end
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'CV not found'
    }, status: :not_found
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

  def authenticate_user!
    unless user_signed_in?
      render json: {
        success: false,
        message: 'Authentication required'
      }, status: :unauthorized
    end
  end

  def cv_params
    params.require(:cv).permit(
      :title,
      :description,
      :target_role,
      :target_company,
      :status,
      :is_public,
      metadata: {},
      personal_info: {},
      education_list: [],
      experience_list: [],
      activities_list: []
    )
  end

  def cv_response(cv)
    {
      id: cv.id,
      title: cv.title,
      description: cv.description,
      target_role: cv.target_role,
      target_company: cv.target_company,
      status: cv.status,
      is_public: cv.is_public,
      metadata: cv.metadata,
      created_at: cv.created_at,
      updated_at: cv.updated_at,
      last_edited_at: cv.last_edited_at,
      # Include full CV data for frontend
      personal_info: cv.cv_personal_info&.as_json(except: [:cv_id, :created_at, :updated_at]),
      education_entries: cv.cv_education_entries.order(:sort_order).map do |entry|
        entry.as_json(except: [:cv_id, :master_education_entry_id, :created_at, :updated_at])
      end,
      experience_entries: cv.cv_experience_entries.order(:sort_order).map do |entry|
        entry.as_json(except: [:cv_id, :master_experience_entry_id, :created_at, :updated_at])
      end,
      activity_entries: cv.cv_activity_entries.order(:sort_order).map do |entry|
        entry.as_json(except: [:cv_id, :master_activity_id, :created_at, :updated_at])
      end
    }
  end

  def update_personal_info(personal_info_params)
    # Permit and sanitize the personal info parameters
    permitted_params = personal_info_params.permit(
      :full_name, :email, :phone, :location, :website, 
      :linkedin_url, :github_url, :professional_summary
    )
    
    # Update or create personal info
    if @cv.cv_personal_info
      @cv.cv_personal_info.update!(permitted_params)
    else
      @cv.create_cv_personal_info!(permitted_params)
    end
  end

  def update_education_entries(education_list)
    # Get existing entries indexed by their current position
    existing_entries = @cv.cv_education_entries.order(:sort_order).to_a
    
    # Process each education entry from the frontend
    education_list.each_with_index do |education_entry, index|
      # Permit and sanitize the education entry parameters
      permitted_params = education_entry.permit(
        :institution, :location, :start_month, :start_year, :end_month, :end_year,
        :program_name, :program_type, :gpa, :is_current, :master_education_entry_id,
        bullet_points: [], achievements: [], honors: [], relevant_coursework: []
      )
      
      # If we have an existing entry at this position, update it
      if existing_entries[index]
        existing_entries[index].update!(permitted_params.merge(sort_order: index))
      else
        # Create a new entry if we don't have one at this position
        @cv.cv_education_entries.create!(permitted_params.merge(sort_order: index))
      end
    end
    
    # Remove any extra entries that are no longer needed
    # (if the new list is shorter than the existing list)
    if existing_entries.length > education_list.length
      entries_to_remove = existing_entries[education_list.length..-1]
      entries_to_remove.each(&:destroy)
    end
  end

  def update_experience_entries(experience_list)
    # Get existing entries indexed by their current position
    existing_entries = @cv.cv_experience_entries.order(:sort_order).to_a
    
    # Process each experience entry from the frontend
    experience_list.each_with_index do |entry_params, index|
      # Permit and sanitize the experience entry parameters
      permitted_params = entry_params.permit(
        :job_title, :company, :company_url, :location, :employment_type,
        :company_description, :start_month, :start_year, :end_month, :end_year,
        :is_current, bullet_points: [], achievements: [], skills_used: [], projects: []
      )
      
      # If we have an existing entry at this position, update it
      if existing_entries[index]
        existing_entries[index].update!(permitted_params.merge(sort_order: index))
      else
        # Create a new entry if we don't have one at this position
        @cv.cv_experience_entries.create!(permitted_params.merge(sort_order: index))
      end
    end
    
    # Remove any extra entries that are no longer needed
    # (if the new list is shorter than the existing list)
    if existing_entries.length > experience_list.length
      entries_to_remove = existing_entries[experience_list.length..-1]
      entries_to_remove.each(&:destroy)
    end
  end

  def update_activity_entries(activities_list)
    # Get existing entries indexed by their current position
    existing_entries = @cv.cv_activity_entries.order(:sort_order).to_a
    
    # Process each activity entry from the frontend
    activities_list.each_with_index do |entry_params, index|
      # Permit and sanitize the activity entry parameters
      permitted_params = entry_params.permit(
        :organization, :role, :location, :activity_type, :url,
        :start_month, :start_year, :end_month, :end_year, :is_current,
        bullet_points: [], achievements: [], skills_demonstrated: []
      )
      
      # If we have an existing entry at this position, update it
      if existing_entries[index]
        existing_entries[index].update!(permitted_params.merge(sort_order: index))
      else
        # Create a new entry if we don't have one at this position
        @cv.cv_activity_entries.create!(permitted_params.merge(sort_order: index))
      end
    end
    
    # Remove any extra entries that are no longer needed
    # (if the new list is shorter than the existing list)
    if existing_entries.length > activities_list.length
      entries_to_remove = existing_entries[activities_list.length..-1]
      entries_to_remove.each(&:destroy)
    end
  end

  def update_snapshots
    # Update the CV's last edited timestamp
    @cv.touch(:last_edited_at)
  end
end