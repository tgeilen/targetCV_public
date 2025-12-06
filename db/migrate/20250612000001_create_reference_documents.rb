class CreateReferenceDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :reference_documents do |t|
      # Polymorphic association to support master and CV entries
      t.references :documentable, polymorphic: true, null: false
      
      # Document metadata
      t.string :title, null: false
      t.text :description
      t.string :document_type, null: false # certificate, transcript, recommendation_letter, portfolio_item, other
      
      # Azure Blob Storage integration
      t.string :azure_blob_key, null: false
      t.string :azure_container, default: 'cv-references'
      
      # File information
      t.string :original_filename, null: false
      t.string :content_type
      t.integer :file_size_bytes
      
      # Organization and validation
      t.integer :sort_order, default: 0
      t.boolean :is_verified, default: false
      
      t.timestamps

      # Indexes for performance - using more specific names to avoid conflicts
      t.index [:documentable_type, :documentable_id], name: 'idx_ref_docs_on_documentable'
      t.index :azure_blob_key, unique: true, name: 'idx_ref_docs_on_azure_blob_key'
      t.index :document_type, name: 'idx_ref_docs_on_document_type'
      t.index [:documentable_type, :documentable_id, :sort_order], name: 'idx_ref_docs_on_documentable_sort'
    end
  end
end