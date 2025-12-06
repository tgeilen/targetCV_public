class CreateCvExperienceEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_experience_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_experience_entry, null: true, foreign_key: true  # Optional origin tracking
      
      # Duplicated fields from master (can be customized for this CV)
      t.string :job_title, null: false
      t.string :company, null: false
      t.string :company_url
      t.string :location
      t.string :employment_type
      t.text :company_description
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :bullet_points         # JSON array - customized for this CV
      t.text :highlighted_skills    # JSON array - skills to emphasize
      t.text :highlighted_projects  # JSON array - projects to highlight
      
      # CV-specific fields
      t.text :additional_context    # Extra details for this specific CV
      t.integer :sort_order, default: 0
      t.boolean :is_highlighted, default: false
      t.string :relevance_score     # High, Medium, Low
      t.timestamps

      t.index [:cv_id, :sort_order]
    end
  end
end 