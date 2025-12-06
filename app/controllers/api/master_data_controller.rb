class Api::MasterDataController < ApplicationController
  before_action :authenticated_user_required

  def all
    begin
      master_data = {
        education: current_user.master_education_entries.active.by_recency.map(&method(:education_to_hash)),
        experience: current_user.master_experience_entries.active.by_recency.map(&method(:experience_to_hash)),
        activities: current_user.master_activities.active.by_recency.map(&method(:activity_to_hash)),
        skills: current_user.master_skill_categories.active.by_order.map(&method(:skill_category_to_hash))
      }

      render json: {
        success: true,
        data: master_data
      }
    rescue => e
      Rails.logger.error "Error fetching master data: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      render json: {
        success: false,
        message: 'Failed to fetch master data',
        error: e.message
      }, status: :internal_server_error
    end
  end

  private

  def education_to_hash(entry)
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
      all_achievements: entry.all_achievements,
      is_archived: entry.is_archived,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end

  def experience_to_hash(entry)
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
      projects_worked_on: entry.projects_worked_on,
      role_variations: entry.role_variations,
      is_archived: entry.is_archived,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end

  def activity_to_hash(entry)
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
      skills_demonstrated: entry.skills_demonstrated,
      is_archived: entry.is_archived,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end

  def skill_category_to_hash(entry)
    {
      id: entry.id,
      category_name: entry.category_name,
      content: entry.content,
      sort_order: entry.sort_order,
      is_archived: entry.is_archived,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end
end