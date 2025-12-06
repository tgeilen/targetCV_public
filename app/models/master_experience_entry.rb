class MasterExperienceEntry < ApplicationRecord
  belongs_to :user
  has_many :cv_experience_entries, dependent: :nullify  # Don't delete CV entries if master is deleted
  has_many :reference_documents, as: :documentable, dependent: :destroy

  validates :job_title, :company, presence: true
  
  scope :active, -> { where(is_archived: false) }
  scope :by_recency, -> { order(start_year: :desc, start_month: :desc) }
  scope :with_references, -> { where(has_references: true) }

  after_update :update_has_references_flag

  def base_bullet_points
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def all_achievements
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def skills_used
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def projects_worked_on
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def has_references?
    reference_documents.exists?
  end

  def references_count
    reference_documents.count
  end

  def references_by_type
    reference_documents.group(:document_type).count
  end

  # Create a CV entry from this master entry
  def to_cv_entry_attributes(customizations = {})
    base_attrs = attributes.except('id', 'user_id', 'created_at', 'updated_at', 'is_archived', 'base_bullet_points', 'all_achievements', 'skills_used', 'projects_worked_on', 'role_variations')
    
    base_attrs.merge(
      bullet_points: customizations[:bullet_points]&.to_json || base_bullet_points.to_json,
      highlighted_skills: customizations[:highlighted_skills]&.to_json,
      highlighted_projects: customizations[:highlighted_projects]&.to_json,
      additional_context: customizations[:additional_context],
      has_references: has_references?,
      reference_notes: reference_notes
    )
  end

  private

  def update_has_references_flag
    update_column(:has_references, reference_documents.exists?) if saved_change_to_attribute?(:reference_documents)
  end
end