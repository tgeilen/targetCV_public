class ReplaceSkillsWithSkillCategories < ActiveRecord::Migration[8.0]
  def change
    # Drop existing skills tables
    drop_table :cv_skill_entries if table_exists?(:cv_skill_entries)
    drop_table :master_skills if table_exists?(:master_skills)
    
    # Create master skill categories table
    create_table :master_skill_categories do |t|
      t.references :user, null: false, foreign_key: true
      t.string :category_name, null: false
      t.text :content, null: false
      t.integer :sort_order, default: 0
      t.boolean :is_archived, default: false
      t.timestamps

      t.index [:user_id, :sort_order]
      t.index [:user_id, :is_archived]
    end

    # Create CV skill category entries table
    create_table :cv_skill_category_entries do |t|
      t.references :cv, null: false, foreign_key: true
      t.references :master_skill_category, null: true, foreign_key: true
      t.string :category_name, null: false
      t.text :content, null: false
      t.integer :sort_order, default: 0
      t.timestamps

      t.index [:cv_id, :sort_order]
    end
  end
end
