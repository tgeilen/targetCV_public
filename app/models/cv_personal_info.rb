class CvPersonalInfo < ApplicationRecord
  belongs_to :cv

  def to_hash
    attributes.except('id', 'cv_id', 'created_at', 'updated_at')
  end
end 