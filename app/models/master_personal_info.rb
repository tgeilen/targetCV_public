class MasterPersonalInfo < ApplicationRecord
  belongs_to :user
  
  scope :active, -> { where(is_active: true) }
  scope :ordered, -> { order(:sort_order, :created_at) }
  
  validates :user_id, presence: true
  # Make validations conditional - only validate if there's actual data
  validates :full_name, presence: true, if: :has_personal_data?
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, if: :has_personal_data?
  
  before_save :set_sort_order
  
  def to_hash
    {
      full_name: full_name,
      email: email,
      phone: phone,
      location: location,
      summary: summary,
      linkedin_url: linkedin_url,
      github_url: github_url,
      portfolio_url: portfolio_url
    }
  end
  
  private
  
  def set_sort_order
    self.sort_order ||= 0
  end
  
  # Check if there's meaningful personal data to validate
  def has_personal_data?
    full_name.present? || email.present? || phone.present? || location.present?
  end
end