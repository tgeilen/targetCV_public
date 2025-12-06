class CvExperienceEntry < ApplicationRecord
  belongs_to :cv
  belongs_to :master_experience_entry, optional: true
  has_many :reference_documents, as: :documentable, dependent: :destroy

  validates :job_title, :company, presence: true

  after_update :update_has_references_flag

  def bullet_points
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def highlighted_skills
    JSON.parse(super || '[]')
  rescue JSON::ParserError
    []
  end

  def highlighted_projects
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

  def to_hash
    attributes.except('id', 'cv_id', 'master_experience_entry_id', 'created_at', 'updated_at')
              .merge(
                'bullet_points' => bullet_points,
                'highlighted_skills' => highlighted_skills,
                'highlighted_projects' => highlighted_projects,
                'has_references' => has_references?,
                'references_count' => references_count
              )
  end

  # Sync this entry with its master (if it has one)
  def sync_from_master!
    return unless master_experience_entry

    update!(master_experience_entry.to_cv_entry_attributes)
  end

  # Copy references from master entry
  def copy_references_from_master!
    return unless master_experience_entry

    master_experience_entry.reference_documents.each do |master_ref|
      begin
        # Copy the actual blob file in Azure storage
        new_blob_key = AzureBlobService.copy_blob(
          master_ref.azure_blob_key,
          master_ref.azure_container,
          master_ref.original_filename
        )
        
        # Create a copy of the reference document for this CV entry
        reference_documents.create!(
          title: master_ref.title,
          description: master_ref.description,
          document_type: master_ref.document_type,
          azure_blob_key: new_blob_key, # Use the new blob key
          azure_container: master_ref.azure_container,
          original_filename: master_ref.original_filename,
          content_type: master_ref.content_type,
          file_size_bytes: master_ref.file_size_bytes,
          sort_order: master_ref.sort_order,
          is_verified: master_ref.is_verified
        )
        
        Rails.logger.info "Successfully copied reference document blob from master: #{master_ref.original_filename}"
      rescue => e
        Rails.logger.error "Failed to copy reference document blob from master: #{e.message}"
        # Continue without the reference document rather than failing the entire copy
      end
    end
  end

  private

  def update_has_references_flag
    update_column(:has_references, reference_documents.exists?) if saved_change_to_attribute?(:reference_documents)
  end
end