class Api::CvSkillCategoryEntriesController < ApplicationController
  before_action :authenticated_user_required
  before_action :set_cv
  before_action :set_cv_skill_category_entry, only: [:show, :update, :destroy]

  # GET /api/cvs/:cv_id/skill_category_entries
  def index
    @cv_skill_category_entries = @cv.cv_skill_category_entries.order(:sort_order)
    
    render json: {
      success: true,
      cv_skill_category_entries: @cv_skill_category_entries.map { |entry| skill_category_entry_response(entry) }
    }
  end

  # GET /api/cvs/:cv_id/skill_category_entries/:id
  def show
    render json: {
      success: true,
      cv_skill_category_entry: skill_category_entry_response(@cv_skill_category_entry)
    }
  end

  # POST /api/cvs/:cv_id/skill_category_entries
  def create
    @cv_skill_category_entry = @cv.cv_skill_category_entries.build(cv_skill_category_entry_params)
    @cv_skill_category_entry.sort_order = @cv.cv_skill_category_entries.maximum(:sort_order).to_i + 1

    if @cv_skill_category_entry.save
      render json: {
        success: true,
        message: 'Skill category entry created successfully',
        cv_skill_category_entry: skill_category_entry_response(@cv_skill_category_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create skill category entry',
        errors: @cv_skill_category_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # POST /api/cvs/:cv_id/skill_category_entries/from_master/:master_skill_category_id
  def create_from_master
    master_skill_category = current_user.master_skill_categories.find(params[:master_skill_category_id])
    @cv_skill_category_entry = @cv.cv_skill_category_entries.build(
      master_skill_category.to_cv_entry_attributes(cv_skill_category_entry_params)
    )
    @cv_skill_category_entry.sort_order = @cv.cv_skill_category_entries.maximum(:sort_order).to_i + 1
    @cv_skill_category_entry.master_skill_category = master_skill_category

    if @cv_skill_category_entry.save
      render json: {
        success: true,
        message: 'Skill category entry created from master successfully',
        cv_skill_category_entry: skill_category_entry_response(@cv_skill_category_entry)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create skill category entry from master',
        errors: @cv_skill_category_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/cvs/:cv_id/skill_category_entries/:id
  def update
    if @cv_skill_category_entry.update(cv_skill_category_entry_params)
      render json: {
        success: true,
        message: 'Skill category entry updated successfully',
        cv_skill_category_entry: skill_category_entry_response(@cv_skill_category_entry)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update skill category entry',
        errors: @cv_skill_category_entry.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/cvs/:cv_id/skill_category_entries/:id
  def destroy
    @cv_skill_category_entry.destroy
    
    render json: {
      success: true,
      message: 'Skill category entry deleted successfully'
    }
  end

  # PATCH /api/cvs/:cv_id/skill_category_entries/reorder
  def reorder
    ActiveRecord::Base.transaction do
      params[:order].each do |order_params|
        @cv.cv_skill_category_entries.find(order_params[:id]).update!(sort_order: order_params[:sort_order])
      end
    end

    render json: {
      success: true,
      message: 'Skill category entries reordered successfully'
    }
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound => e
    render json: {
      success: false,
      message: 'Failed to reorder skill category entries',
      error: e.message
    }, status: :unprocessable_entity
  end

  private

  def set_cv
    @cv = current_user.cvs.find(params[:cv_id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'CV not found'
    }, status: :not_found
  end

  def set_cv_skill_category_entry
    @cv_skill_category_entry = @cv.cv_skill_category_entries.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Skill category entry not found'
    }, status: :not_found
  end

  def cv_skill_category_entry_params
    params.require(:cv_skill_category_entry).permit(
      :category_name,
      :content
    )
  end

  def skill_category_entry_response(entry)
    {
      id: entry.id,
      category_name: entry.category_name,
      content: entry.content,
      sort_order: entry.sort_order,
      master_skill_category_id: entry.master_skill_category_id,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end
end