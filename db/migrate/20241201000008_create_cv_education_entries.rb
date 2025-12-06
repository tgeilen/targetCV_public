class CreateCvEducationEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_education_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_education_entry, null: true, foreign_key: true  # Optional origin tracking
      
      # Duplicated fields from master (can be customized for this CV)
      t.string :institution, null: false
      t.string :location
      t.string :program_name
      t.string :program_type
      t.string :field_of_study
      t.string :gpa
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :bullet_points         # JSON array - customized for this CV
      
      # CV-specific fields
      t.boolean :show_gpa, default: true
      t.text :additional_notes      # Extra context for this CV
      t.integer :sort_order, default: 0
      t.boolean :is_highlighted, default: false
      t.timestamps

      t.index [:cv_id, :sort_order]
    end
  end
end 