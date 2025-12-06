class CreateCvActivityEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_activity_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_activity, null: true, foreign_key: true  # Optional origin tracking
      
      # Duplicated fields from master (can be customized for this CV)
      t.string :organization, null: false
      t.string :role
      t.string :location
      t.string :activity_type
      t.string :url
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :bullet_points         # JSON array - customized for this CV
      t.text :highlighted_skills    # JSON array - skills relevant to target role
      
      # CV-specific fields
      t.text :additional_context
      t.integer :sort_order, default: 0
      t.boolean :is_highlighted, default: false
      t.timestamps

      t.index [:cv_id, :sort_order]
    end
  end
end 