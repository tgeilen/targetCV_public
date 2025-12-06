class Cv < ApplicationRecord
  belongs_to :user, optional: true  # Allow guest users
  
  # Keep existing associations for backward compatibility
  has_one :cv_personal_info, dependent: :destroy
  has_many :cv_education_entries, -> { order(:sort_order) }, dependent: :destroy
  has_many :cv_experience_entries, -> { order(:sort_order) }, dependent: :destroy
  has_many :cv_activity_entries, -> { order(:sort_order) }, dependent: :destroy
  has_many :cv_skill_category_entries, -> { order(:sort_order) }, dependent: :destroy
  has_many :cv_exports, dependent: :destroy

  validates :title, presence: true
  validates :status, inclusion: { in: %w[draft published archived] }

  before_save :update_last_edited_at

  # Reference document helper methods
  def has_any_references?
    cv_experience_entries.any?(&:has_references?) ||
    cv_education_entries.any?(&:has_references?) ||
    cv_activity_entries.any?(&:has_references?)
  end

  def total_references_count
    cv_experience_entries.sum(&:references_count) +
    cv_education_entries.sum(&:references_count) +
    cv_activity_entries.sum(&:references_count)
  end

  def references_by_section
    {
      experience: cv_experience_entries.select(&:has_references?).sum(&:references_count),
      education: cv_education_entries.select(&:has_references?).sum(&:references_count),
      activities: cv_activity_entries.select(&:has_references?).sum(&:references_count)
    }
  end

  def entries_with_references
    [
      cv_experience_entries.select(&:has_references?),
      cv_education_entries.select(&:has_references?),
      cv_activity_entries.select(&:has_references?)
    ].flatten
  end

  # Generate CV data for frontend - now uses JSON snapshots if available, fallback to relations
  def to_hash
    {
      id: id,
      title: title,
      target_role: target_role,
      target_company: target_company,
      personal_info: get_personal_info_data,
      education_list: get_education_data,
      experience_list: get_experience_data,
      activities_list: get_activities_data,
      skill_categories_list: get_skill_categories_data,
      has_references: has_any_references?,
      total_references: total_references_count,
      references_by_section: references_by_section
    }
  end

  # Create a CV snapshot from user's current master data
  def create_master_data_snapshot!
    return unless user

    transaction do
      self.personal_info_snapshot = extract_personal_info_from_user
      self.education_snapshot = user.master_education_entries.active.map(&method(:extract_education_data))
      self.experience_snapshot = user.master_experience_entries.active.map(&method(:extract_experience_data))
      self.activities_snapshot = user.master_activities.active.map(&method(:extract_activity_data))
      self.skills_snapshot = user.master_skill_categories.active.map(&method(:extract_skill_category_data))
      self.master_data_snapshot_at = Time.current
      save!
    end
  end

  # Update CV with current master data (user can choose to sync old CVs)
  def sync_with_current_master_data!
    create_master_data_snapshot!
    
    # Also update the traditional CV tables for full compatibility
    sync_traditional_cv_tables!
  end

  # Check if master data has changed since this CV's snapshot
  def master_data_outdated?
    return false unless user && master_data_snapshot_at

    user.master_education_entries.active.where('updated_at > ?', master_data_snapshot_at).exists? ||
    user.master_experience_entries.active.where('updated_at > ?', master_data_snapshot_at).exists? ||
    user.master_activities.active.where('updated_at > ?', master_data_snapshot_at).exists? ||
    user.master_skill_categories.active.where('updated_at > ?', master_data_snapshot_at).exists?
  end

  # Get diff between current master data and snapshot
  def master_data_diff
    return {} unless user && master_data_snapshot_at

    {
      education_changes: count_changes(user.master_education_entries.active, education_snapshot),
      experience_changes: count_changes(user.master_experience_entries.active, experience_snapshot),
      activities_changes: count_changes(user.master_activities.active, activities_snapshot),
      skill_categories_changes: count_changes(user.master_skill_categories.active, skills_snapshot)
    }
  end

  private

  # Data retrieval methods - prefer snapshots over relations for performance
  def get_personal_info_data
    if personal_info_snapshot.present?
      personal_info_snapshot.with_indifferent_access
    else
      cv_personal_info&.to_hash || {}
    end
  end

  def get_education_data
    if education_snapshot.present?
      education_snapshot
    else
      cv_education_entries.map(&:to_hash)
    end
  end

  def get_experience_data
    if experience_snapshot.present?
      experience_snapshot
    else
      cv_experience_entries.map(&:to_hash)
    end
  end

  def get_activities_data
    if activities_snapshot.present?
      activities_snapshot
    else
      cv_activity_entries.map(&:to_hash)
    end
  end

  def get_skill_categories_data
    if skills_snapshot.present?
      skills_snapshot
    else
      cv_skill_category_entries.map(&:to_hash)
    end
  end

  # Extract data from user's profile for snapshots
  def extract_personal_info_from_user
    personal_info = user.current_personal_info
    
    {
      full_name: user.full_name,
      email: user.email,
      phone: personal_info&.phone,
      location: personal_info&.location,
      website: personal_info&.portfolio_url,
      linkedin_url: personal_info&.linkedin_url,
      github_url: personal_info&.github_url,
      professional_summary: personal_info&.summary
    }
  end

  def extract_education_data(education_entry)
    {
      institution: education_entry.institution,
      location: education_entry.location,
      program_name: education_entry.program_name,
      program_type: education_entry.program_type,
      field_of_study: education_entry.field_of_study,
      gpa: education_entry.gpa,
      start_month: education_entry.start_month,
      start_year: education_entry.start_year,
      end_month: education_entry.end_month,
      end_year: education_entry.end_year,
      is_current: education_entry.is_current,
      bullet_points: parse_bullet_points(education_entry.base_bullet_points),
      achievements: parse_bullet_points(education_entry.all_achievements)
    }
  end

  def extract_experience_data(experience_entry)
    {
      job_title: experience_entry.job_title,
      company: experience_entry.company,
      company_url: experience_entry.company_url,
      location: experience_entry.location,
      employment_type: experience_entry.employment_type,
      company_description: experience_entry.company_description,
      start_month: experience_entry.start_month,
      start_year: experience_entry.start_year,
      end_month: experience_entry.end_month,
      end_year: experience_entry.end_year,
      is_current: experience_entry.is_current,
      bullet_points: parse_bullet_points(experience_entry.base_bullet_points),
      achievements: parse_bullet_points(experience_entry.all_achievements),
      skills_used: parse_bullet_points(experience_entry.skills_used),
      projects: parse_bullet_points(experience_entry.projects_worked_on)
    }
  end

  def extract_activity_data(activity_entry)
    {
      organization: activity_entry.organization,
      role: activity_entry.role,
      location: activity_entry.location,
      activity_type: activity_entry.activity_type,
      url: activity_entry.url,
      start_month: activity_entry.start_month,
      start_year: activity_entry.start_year,
      end_month: activity_entry.end_month,
      end_year: activity_entry.end_year,
      is_current: activity_entry.is_current,
      bullet_points: parse_bullet_points(activity_entry.base_bullet_points),
      achievements: parse_bullet_points(activity_entry.all_achievements),
      skills_demonstrated: parse_bullet_points(activity_entry.skills_demonstrated)
    }
  end

  def extract_skill_category_data(skill_category_entry)
    {
      category_name: skill_category_entry.category_name,
      content: skill_category_entry.content,
      sort_order: skill_category_entry.sort_order
    }
  end

  # Sync snapshots back to traditional CV tables (for full compatibility)
  def sync_traditional_cv_tables!
    return unless personal_info_snapshot || education_snapshot || experience_snapshot

    transaction do
      sync_personal_info_table if personal_info_snapshot
      sync_education_tables if education_snapshot
      sync_experience_tables if experience_snapshot
      sync_activity_tables if activities_snapshot
      sync_skill_category_tables if skills_snapshot
    end
  end

  def sync_personal_info_table
    info = personal_info_snapshot.with_indifferent_access
    if cv_personal_info
      cv_personal_info.update!(info)
    else
      create_cv_personal_info!(info)
    end
  end

  def sync_education_tables
    cv_education_entries.destroy_all
    education_snapshot.each_with_index do |edu_data, index|
      cv_education_entries.create!(
        edu_data.merge(sort_order: index)
      )
    end
  end

  def sync_experience_tables
    cv_experience_entries.destroy_all
    experience_snapshot.each_with_index do |exp_data, index|
      cv_experience_entries.create!(
        exp_data.merge(sort_order: index)
      )
    end
  end

  def sync_activity_tables
    cv_activity_entries.destroy_all
    activities_snapshot.each_with_index do |act_data, index|
      cv_activity_entries.create!(
        act_data.merge(sort_order: index)
      )
    end
  end

  def sync_skill_category_tables
    cv_skill_category_entries.destroy_all
    skills_snapshot.each_with_index do |skill_category_data, index|
      cv_skill_category_entries.create!(
        skill_category_data.merge(sort_order: index)
      )
    end
  end

  # Utility methods
  def parse_bullet_points(data)
    return [] if data.blank?
    
    # Handle different input types
    case data
    when Array
      # If it's already an array (from master models), clean and return
      data.map(&:to_s).map(&:strip).reject(&:blank?)
    when String
      # If it's a string, split by newlines and clean
      data.split("\n").map(&:strip).reject(&:blank?)
    else
      # Convert other types to string and process
      data.to_s.split("\n").map(&:strip).reject(&:blank?)
    end
  end

  def count_changes(current_entries, snapshot_data)
    return 0 unless snapshot_data.is_a?(Array)
    
    current_count = current_entries.count
    snapshot_count = snapshot_data.size
    
    # Simple count-based change detection for now
    # Could be enhanced with more sophisticated diffing
    (current_count - snapshot_count).abs
  end

  def update_last_edited_at
    self.last_edited_at = Time.current if changed?
  end

  # Backwards compatibility check
  def profile_updated_since_creation?
    master_data_outdated?
  end
end