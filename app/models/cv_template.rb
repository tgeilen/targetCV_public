class CvTemplate < ApplicationRecord
  validates :name, presence: true
  validates :category, inclusion: { in: %w[professional academic creative tech] }

  scope :active, -> { where(is_active: true) }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_industry, ->(industry) { where(industry_focus: industry) }

  def recommended_sections
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def increment_usage!
    increment!(:usage_count)
  end
end 