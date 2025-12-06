class CreateCvSkillEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cv_skill_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_skill, null: true, foreign_key: true  # Optional origin tracking
      
      # Duplicated fields from master (can be customized for this CV)
      t.string :name, null: false
      t.string :category
      t.string :proficiency_level
      t.integer :years_experience
      t.text :context_used          # JSON - customized context for this CV
      t.boolean :is_certified
      
      # CV-specific fields
      t.text :additional_context    # How this skill applies to target role
      t.integer :sort_order, default: 0
      t.boolean :is_highlighted, default: false
      t.timestamps

      t.index [:cv_id, :sort_order]
    end
  end
end 