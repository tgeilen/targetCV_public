class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable, :confirmable

  has_many :cvs, dependent: :destroy
  has_many :master_personal_infos, dependent: :destroy
  has_many :master_education_entries, dependent: :destroy
  has_many :master_experience_entries, dependent: :destroy
  has_many :master_activities, dependent: :destroy
  has_many :master_skill_categories, dependent: :destroy
  has_many :cv_exports, dependent: :destroy

  validates :first_name, :last_name, presence: true

  def full_name
    "#{first_name} #{last_name}".strip
  end

  # Get current active personal info (there should typically be only one active)
  def current_personal_info
    master_personal_infos.active.ordered.first
  end

  # Get user's complete profile for CV creation
  def profile_data
    {
      personal_info: current_personal_info&.to_hash || {},
      education: master_education_entries.active.by_recency,
      experience: master_experience_entries.active.by_recency,
      activities: master_activities.active.by_recency,
      skill_categories: master_skill_categories.active.by_order
    }
  end
end