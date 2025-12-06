class CreateMasterActivities < ActiveRecord::Migration[8.0]
  def change
    create_table :master_activities do |t|
      t.references :user, null: false, foreign_key: true
      t.string :organization, null: false
      t.string :role
      t.string :location
      t.string :activity_type  # extracurricular, volunteer, project, leadership
      t.string :url
      t.integer :start_month
      t.integer :start_year
      t.integer :end_month
      t.integer :end_year
      t.boolean :is_current, default: false
      t.text :base_bullet_points    # JSON array
      t.text :all_achievements      # JSON array
      t.text :skills_demonstrated   # JSON array
      t.boolean :is_archived, default: false
      t.timestamps

      t.index [:user_id, :is_archived]
      t.index :activity_type
    end
  end
end 