class Api::MasterSkillCategoriesController < ApplicationController
  before_action :authenticated_user_required
  before_action :set_master_skill_category, only: [:show, :update, :destroy]
  
  # GET /api/master_skill_categories
  def index
    @master_skill_categories = current_user.master_skill_categories
                                         .active
                                         .by_order
    
    render json: {
      success: true,
      master_skill_categories: @master_skill_categories.map { |category| skill_category_response(category) }
    }
  end

  # GET /api/master_skill_categories/:id
  def show
    render json: {
      success: true,
      master_skill_category: skill_category_response(@master_skill_category)
    }
  end

  # POST /api/master_skill_categories
  def create
    @master_skill_category = current_user.master_skill_categories.build(master_skill_category_params)

    if @master_skill_category.save
      render json: {
        success: true,
        message: 'Skill category created successfully',
        master_skill_category: skill_category_response(@master_skill_category)
      }, status: :created
    else
      render json: {
        success: false,
        message: 'Failed to create skill category',
        errors: @master_skill_category.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/master_skill_categories/:id
  def update
    if @master_skill_category.update(master_skill_category_params)
      render json: {
        success: true,
        message: 'Skill category updated successfully',
        master_skill_category: skill_category_response(@master_skill_category)
      }
    else
      render json: {
        success: false,
        message: 'Failed to update skill category',
        errors: @master_skill_category.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/master_skill_categories/:id
  def destroy
    @master_skill_category.update(is_archived: true)
    
    render json: {
      success: true,
      message: 'Skill category archived successfully'
    }
  end

  private

  def set_master_skill_category
    @master_skill_category = current_user.master_skill_categories.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: {
      success: false,
      message: 'Skill category not found'
    }, status: :not_found
  end

  def master_skill_category_params
    params.require(:master_skill_category).permit(:category_name, :content, :sort_order)
  end

  def skill_category_response(category)
    {
      id: category.id,
      category_name: category.category_name,
      content: category.content,
      sort_order: category.sort_order,
      is_archived: category.is_archived,
      created_at: category.created_at,
      updated_at: category.updated_at
    }
  end
end