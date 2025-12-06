class AddReferenceFieldsToEntries < ActiveRecord::Migration[8.0]
  def change
    # Add reference tracking to master entries
    add_column :master_education_entries, :has_references, :boolean, default: false
    add_column :master_education_entries, :reference_notes, :text
    
    add_column :master_experience_entries, :has_references, :boolean, default: false
    add_column :master_experience_entries, :reference_notes, :text
    
    add_column :master_activities, :has_references, :boolean, default: false
    add_column :master_activities, :reference_notes, :text
    
    # Add reference tracking to CV entries
    add_column :cv_education_entries, :has_references, :boolean, default: false
    add_column :cv_education_entries, :reference_notes, :text
    
    add_column :cv_experience_entries, :has_references, :boolean, default: false
    add_column :cv_experience_entries, :reference_notes, :text
    
    add_column :cv_activity_entries, :has_references, :boolean, default: false
    add_column :cv_activity_entries, :reference_notes, :text
    
    # Add reference options to CV exports
    add_column :cv_exports, :include_references, :boolean, default: false
    add_column :cv_exports, :references_package_size_bytes, :integer
    add_column :cv_exports, :references_count, :integer, default: 0
    
    # Add indexes for performance
    add_index :master_education_entries, :has_references
    add_index :master_experience_entries, :has_references  
    add_index :master_activities, :has_references
    add_index :cv_education_entries, :has_references
    add_index :cv_experience_entries, :has_references
    add_index :cv_activity_entries, :has_references
    add_index :cv_exports, :include_references
  end
end