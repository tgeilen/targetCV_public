class CreateMasterEducationEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :master_education_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.string :institution, null: false
      t.string :location
      t.string :program_name
      t.string :program_type  # Bachelor, Master, PhD, Certificate, etc.
      t.string :field_of_study
      t.string :gpa  # "3.8", "3.8/4.0", "First Class Honours", "85%", etc.
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :base_bullet_points    # JSON array - default/master bullet points
      t.text :all_achievements      # JSON array - comprehensive list of achievements
      t.boolean :is_archived, default: false
      t.timestamps

      t.index [:user_id, :is_archived]
    end
  end
end 