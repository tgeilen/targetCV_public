class CreateMasterExperienceEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :master_experience_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.string :job_title, null: false
      t.string :company, null: false
      t.string :company_url
      t.string :location
      t.string :employment_type  # full-time, part-time, contract, intern
      t.text :company_description
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :base_bullet_points       # JSON array - default description
      t.text :all_achievements         # JSON array - comprehensive achievements
      t.text :skills_used             # JSON array - technologies, tools used
      t.text :projects_worked_on       # JSON array - specific projects
      t.json :role_variations          # Store different job titles for different contexts
      t.boolean :is_archived, default: false
      t.timestamps

      t.index [:user_id, :is_archived]
      t.index :company
    end
  end
end 