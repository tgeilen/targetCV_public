class CreateMasterSkills < ActiveRecord::Migration[8.0]
  def change
    create_table :master_skills do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :category  # programming, frameworks, tools, languages, soft_skills
      t.string :proficiency_level  # beginner, intermediate, advanced, expert
      t.integer :years_experience
      t.text :context_used         # JSON - where/how this skill was used
      t.boolean :is_certified      # Professional certification exists
      t.boolean :is_archived, default: false
      t.timestamps

      t.index [:user_id, :category]
      t.index [:user_id, :is_archived]
    end
  end
end 