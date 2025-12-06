class CvExport < ApplicationRecord
  belongs_to :cv
  belongs_to :user, optional: true

  validates :export_format, inclusion: { in: %w[pdf docx latex html] }

  scope :by_format, ->(format) { where(export_format: format) }
  scope :recent, -> { order(created_at: :desc) }
  scope :for_role, ->(role) { where(target_role: role) }

  def file_size_mb
    return 0 unless file_size_bytes
    (file_size_bytes / 1_048_576.0).round(2)
  end
end 