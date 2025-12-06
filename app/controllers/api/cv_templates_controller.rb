class Api::CvTemplatesController < ApplicationController
  before_action :authenticated_user_required
  before_action :set_cv_template, only: [:show, :update, :destroy]

  # GET /api/cv_templates
  def index
    @cv_templates = CvTemplate.active.order(:name)
    
    render json: {
      success: true,
      cv_templates: @cv_templates.map { |template| template_response(template) }
    }
  end

  # GET /api/cv_templates/:id
  def show
    render json: {
      success: true,
      cv_template: template_response(@cv_template)
    }
  end

  # POST /api/cv_templates
  def create
    @cv_template = CvTemplate.new(cv_template_params)
    @cv_template.created_by = current_user

    if @cv_template.save
      render json: {
        success: true,
        message: 'Template created successfully',
        cv_template: template_response(@cv_template)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create template',
        errors: @cv_template.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/cv_templates/:id
  def update
    if @cv_template.update(cv_template_params)
      render json: {
        success: true,
        message: 'Template updated successfully',
        cv_template: template_response(@cv_template)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update template',
        errors: @cv_template.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/cv_templates/:id
  def destroy
    @cv_template.update(is_archived: true)
    
    render json: {
      success: true,
      message: 'Template archived successfully'
    }
  end

  # POST /api/cv_templates/:id/preview
  def preview
    @cv_template = CvTemplate.find(params[:id])
    
    # Generate a preview using sample data or provided data
    preview_data = params[:preview_data].presence || sample_cv_data
    
    begin
      preview_html = @cv_template.render_preview(preview_data)
      
      render json: {
        success: true,
        preview_html: preview_html
      }
    rescue => e
      render json: {
        success: false,
        message: 'Failed to generate preview',
        error: e.message
      }, status: :unprocessable_entity
    end
  end

  private

  def set_cv_template
    @cv_template = CvTemplate.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Template not found'
    }, status: :not_found
  end

  def cv_template_params
    params.require(:cv_template).permit(
      :name,
      :description,
      :format,
      :is_public,
      :content,
      :stylesheet,
      :preview_image,
      settings: {},
      metadata: {}
    )
  end

  def template_response(template)
    {
      id: template.id,
      name: template.name,
      description: template.description,
      format: template.format,
      is_public: template.is_public,
      settings: template.settings,
      metadata: template.metadata,
      preview_image_url: template.preview_image.attached? ? 
        Rails.application.routes.url_helpers.rails_blob_path(template.preview_image, only_path: true) : nil,
      created_by_id: template.created_by_id,
      is_archived: template.is_archived,
      created_at: template.created_at,
      updated_at: template.updated_at
    }
  end

  def sample_cv_data
    {
      personal_info: {
        full_name: 'John Doe',
        email: 'john@example.com',
        phone: '+1 234 567 8900',
        location: 'New York, NY'
      },
      education_list: [{
        institution: 'Sample University',
        program_name: 'Computer Science',
        start_date: '2015-09',
        end_date: '2019-05'
      }],
      experience_list: [{
        company: 'Tech Corp',
        job_title: 'Software Engineer',
        start_date: '2019-06',
        is_current: true
      }]
    }
  end
end 