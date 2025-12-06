class MasterSkillCategory < ApplicationRecord
  belongs_to :user
  has_many :cv_skill_category_entries, dependent: :nullify

  validates :category_name, :content, presence: true
  
  scope :active, -> { where(is_archived: false) }
  scope :by_order, -> { order(:sort_order, :category_name) }

  # Create a CV entry from this master entry
  def to_cv_entry_attributes(customizations = {})
    base_attrs = attributes.except('id', 'user_id', 'created_at', 'updated_at', 'is_archived')
    
    base_attrs.merge(
      content: customizations[:content] || content
    )
  end
end