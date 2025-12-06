class CvSkillCategoryEntry < ApplicationRecord
  belongs_to :cv
  belongs_to :master_skill_category, optional: true

  validates :category_name, :content, presence: true

  def to_hash
    attributes.except('id', 'cv_id', 'master_skill_category_id', 'created_at', 'updated_at')
  end

  # Sync this entry with its master (if it has one)
  def sync_from_master!
    return unless master_skill_category

    update!(master_skill_category.to_cv_entry_attributes)
  end
end