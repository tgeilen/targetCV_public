class ReferenceDocument < ApplicationRecord
  belongs_to :documentable, polymorphic: true
  
  validates :title, :azure_blob_key, :original_filename, :document_type, presence: true
  validates :document_type, inclusion: { 
    in: %w[certificate transcript recommendation_letter portfolio_item contract_offer performance_review other] 
  }
  validates :azure_blob_key, uniqueness: true
  validates :file_size_bytes, presence: true, numericality: { greater_than: 0 }
  
  scope :by_type, ->(type) { where(document_type: type) }
  scope :ordered, -> { order(:sort_order, :title) }
  scope :verified, -> { where(is_verified: true) }
  
  before_destroy :cleanup_azure_blob
  
  def azure_blob_url(expires_in: 1.hour)
    AzureBlobService.generate_url(azure_blob_key, azure_container, expires_in)
  end
  
  def file_size_mb
    return 0 unless file_size_bytes
    (file_size_bytes / 1_048_576.0).round(2)
  end
  
  def file_size_human
    return "0 B" unless file_size_bytes
    
    units = %w[B KB MB GB]
    size = file_size_bytes.to_f
    unit_index = 0
    
    while size >= 1024 && unit_index < units.length - 1
      size /= 1024
      unit_index += 1
    end
    
    "#{size.round(1)} #{units[unit_index]}"
  end
  
  def document_type_human
    document_type.humanize.titleize
  end
  
  def is_image?
    content_type&.start_with?('image/')
  end
  
  def is_pdf?
    content_type == 'application/pdf'
  end
  
  def is_document?
    %w[
      application/pdf
      application/msword
      application/vnd.openxmlformats-officedocument.wordprocessingml.document
      text/plain
    ].include?(content_type)
  end
  
  private
  
  def cleanup_azure_blob
    AzureBlobService.delete(azure_blob_key, azure_container) if azure_blob_key.present?
  rescue => e
    Rails.logger.error "Failed to cleanup Azure blob #{azure_blob_key}: #{e.message}"
    # Don't raise error to prevent blocking deletion
  end
end